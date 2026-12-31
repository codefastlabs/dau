import DauEngine
import DauShared
import Foundation

/// Word-ending keys and events that the input method may not receive (`UnseenWordEnd`).
extension InPlaceComposer {
    /// ⌘ went down: the app may run a shortcut whose key never reaches the input method (Zed's
    /// ⌘S), so a word end the input method never saw is looked for now
    /// (`endWordBeforeUnseenEnd`). The word being typed goes on, as ⌘ alone ends nothing: the
    /// letters after that word end, or with no such end (nil) the word as it was.
    public mutating func commandDown(engine: inout VietEngine, client: some InPlaceClient)
        -> Outcome?
    {
        endWordAtModifier(isCommand: true, engine: &engine, client: client)
    }

    /// ⌃ went down, as `commandDown`: Zed runs ⌃E itself too. An app that gives Return is not
    /// asked (N3), nor is one while ⌘ is down: whitespace found then may be a shortcut's own.
    public mutating func controlDown(engine: inout VietEngine, client: some InPlaceClient)
        -> Outcome?
    {
        guard wordEndDelivery != .given, !wordState.lookedAtCommandDown else { return nil }
        return endWordAtModifier(isCommand: false, engine: &engine, client: client)
    }

    /// A mouse button went down: a word end the input method never saw is looked for before the
    /// click moves the caret, in an app that may withhold Return (N3). The caller resets the word.
    mutating func endWordAtClick(engine: VietEngine, client: some InPlaceClient) -> Outcome? {
        guard wordEndDelivery != .given, !wordState.commitPending else { return nil }
        return endWordBeforeUnseenEnd(engine: engine, client: client)
    }

    private mutating func endWordAtModifier(
        isCommand: Bool, engine: inout VietEngine, client: some InPlaceClient
    ) -> Outcome? {
        guard !wordState.commitPending else { return nil }
        thisKey.wordAfterUnseenEnd = nil
        wordState.lookedAtCommandDown = false
        let ended = endWordBeforeUnseenEnd(engine: engine, client: client)
        wordState.lookedAtCommandDown = isCommand
        guard let after = thisKey.wordAfterUnseenEnd else { return nil }
        guard after.engine.isComposing else {
            reset(engine: &engine)
            return ended
        }
        wordState.keysAtCaret = []
        continueAfterUnseenEnd(after, engine: &engine)
        return ended
    }

    /// Return, Tab, keypad Enter: restore the word if needed (D4), then let the app handle
    /// the key, whose effect is unknown (Tab may focus another field). A field that selects
    /// then types would run the key on the selection and drop the restored word, so there
    /// the word stays as shown (`FieldReplacement`).
    mutating func handleEndWord(engine: inout VietEngine, client: some InPlaceClient)
        -> Outcome
    {
        var result = Outcome()
        let wordBefore = engine.isComposing ? engine.shown : nil
        let ending = engine
        var remembered: RestoredDouble?
        var restored: RestoredWord?
        if engine.isComposing, engine.lastShown == nil, engine.options.autoRestore,
            let passThroughWord = wordState.passThroughWord, !passThroughWord.isEmpty
        {
            restored = RestoredWord(shown: passThroughWord)
        }
        let end = engine.endWord()
        if case .passThrough = end, ending.lastShown != nil, let wordBefore {
            restored = Self.restoredWord(ending, word: wordBefore, deleteCount: 0, insert: [])
        }
        if case .replace(let deleteCount, let insert) = end {
            if activation.field.classification == .selectsThenTypes {
                result.restoreSkipped = true
            } else {
                result = replace(
                    deleteCount: deleteCount, insert: insert, selection: nil, client: client,
                    word: wordBefore, keyOnWord: (ending, .wordEnd))
                if result.kind != .mismatch, result.kind != .unsupported,
                    thisKey.wordAfterUnseenEnd == nil, let wordBefore
                {
                    remembered = Self.restoredDouble(
                        ending, word: wordBefore, deleteCount: deleteCount,
                        insert: Array(insert))
                    restored = Self.restoredWord(
                        ending, word: wordBefore, deleteCount: deleteCount,
                        insert: Array(insert))
                }
            }
        }
        reset(engine: &engine)
        lastKey.restoredDouble = remembered
        lastKey.restoredWord = restored
        result.consumed = false
        return result
    }
    /// The key put `typed` at the caret without a range and its word goes on: an unseen word
    /// end may follow it (`UnseenWordEnd`).
    mutating func noteKeyAtCaret(
        _ scalar: Unicode.Scalar, typed: String, engineAtKey: VietEngine,
        engine: VietEngine
    ) {
        guard engine.isComposing else { return }
        var keys = thisKey.keysAtCaret
        thisKey.keysAtCaret = []  // not read past this point of the key; keeps the buffer unique
        if keys.count >= UnseenWordEnd.keyLimit {
            keys.removeFirst(keys.count - UnseenWordEnd.keyLimit + 1)
        }
        keys.append(
            UnseenWordEnd.KeyAtCaret(
                engineBefore: engineAtKey, key: scalar, typed: Array(typed.utf16)))
        wordState.keysAtCaret = keys
    }

    /// The unseen word end that `read`, made before `selection`, shows in the word `keyOnWord`
    /// holds.
    private func unseenEnd(
        in read: Read?, at selection: NSRange,
        _ keyOnWord: (engine: VietEngine, key: UnseenWordEnd.Key)
    ) -> UnseenWordEnd? {
        guard tracker.coordinates == .document, selection.length == 0,
            let followed = tracker.followed.caret,
            let read, read.location == selection.location, let text = read.text
        else { return nil }
        return UnseenWordEnd.find(
            read: Array(text.utf16), caret: selection.location, followed: followed,
            word: keyOnWord.engine, key: keyOnWord.key,
            keysAtCaret: thisKey.keysAtCaret, typedSinceAnswer: thisKey.typedSinceAnswer.units,
            passedThrough: thisKey.passThroughWord ?? [])
    }

    /// The same, with the key's one read (N3) made for it.
    mutating func unseenEnd(
        at selection: NSRange, _ keyOnWord: (engine: VietEngine, key: UnseenWordEnd.Key),
        client: some InPlaceClient
    ) -> UnseenWordEnd? {
        guard selection.length == 0, selection.location != NSNotFound,
            selection.location > tracker.followed.caret ?? .max,
            readOnce(before: selection.location, client: client) != nil
        else { return nil }
        return unseenEnd(in: thisKey.read, at: selection, keyOnWord)
    }

    /// The text read before `selection` shows an unseen word end in the word `keyOnWord` holds
    /// (`UnseenWordEnd.find`): the caret is anchored at the app's answer and the split is sent
    /// in one `insertText`, unless it changes no text (Return, or a key that undoes a mark the
    /// text does not show). nil: no such word end.
    mutating func endWordAtUnseenBoundary(
        _ keyOnWord: (engine: VietEngine, key: UnseenWordEnd.Key),
        selection: NSRange, attempt: Attempt,
        client: some InPlaceClient
    ) -> Outcome? {
        guard let unseenEnd = unseenEnd(in: thisKey.read, at: selection, keyOnWord),
            ClientRange.isUsable(position: selection.location)
        else { return nil }
        tracker.anchor(at: selection.location)
        thisKey.wordAfterUnseenEnd = unseenEnd
        wordEndDelivery.noteWithheld()
        var attempt = attempt
        attempt.followedCaret = selection.location
        guard unseenEnd.changesText else {
            var outcome = Outcome(consumed: true, kind: .unseenWordEnd)
            outcome.attempt = attempt
            return outcome
        }
        return replaceAtFollowed(
            selection.location, deleteCount: unseenEnd.range.length, text: unseenEnd.text,
            kind: .unseenWordEnd, attempt: attempt, client: client)
    }

    /// A key that ends the word without a restore (D4) is about to go to the app: a word end the
    /// input method never saw may stand before the caret, with no read since (`UnseenWordEnd`).
    /// Asks only when the word would change at its end: one `selectedRange`, then at most one
    /// read and one `insertText` (N3). `thisKey.wordAfterUnseenEnd` is the word after it, set also when
    /// the end changed no text. nil: nothing sent. `endingBefore`: an earlier state of the word
    /// that may have ended there. `answered`: what the key has asked the app for already.
    mutating func endWordBeforeUnseenEnd(
        engine: VietEngine, endingBefore: VietEngine? = nil,
        answered: (selection: NSRange, read: Read?)? = nil, client: some InPlaceClient
    ) -> Outcome? {
        guard !wordState.lookedAtCommandDown,
            wordChangesAtEnd(engine) || endingBefore.map(wordChangesAtEnd) == true,
            !readUnavailable,
            tracker.coordinates == .document,
            activation.field.classification != .selectsThenTypes,
            let followed = tracker.followed.caret
        else { return nil }
        let typed = wordState.typedSinceAnswer.units  // the ask clears it
        let selection = answered?.selection ?? currentAnswer(of: client)
        guard selection.length == 0, selection.location != NSNotFound,
            selection.location > followed,
            let text = answered?.read.map(\.text)
                ?? readForWordEnd(before: selection.location, client: client),
            case let read = Array(text.utf16),
            !isProvedLate(read, at: selection, word: engine),
            let unseenEnd = UnseenWordEnd.find(
                read: read, caret: selection.location, followed: followed,
                word: engine, key: .other, keysAtCaret: wordState.keysAtCaret,
                typedSinceAnswer: typed),
            ClientRange.isUsable(position: selection.location)
        else { return nil }
        tracker.anchor(at: selection.location)
        thisKey.wordAfterUnseenEnd = unseenEnd
        wordEndDelivery.noteWithheld()
        guard unseenEnd.changesText else {
            tracker.endWord()
            return nil
        }
        var outcome = replaceAtFollowed(
            selection.location, deleteCount: unseenEnd.range.length, text: unseenEnd.text,
            kind: .unseenWordEnd,
            attempt: Attempt(
                deleteCount: unseenEnd.range.length, selection: selection,
                predictedCaret: nil, followedCaret: selection.location,
                insertedLength: unseenEnd.text.utf16.count),
            client: client)
        outcome.consumed = false
        return outcome
    }

    /// A character of a word whose next letters may stand after a word end the input method never
    /// saw: when the key would act differently on such a new word, one `selectedRange` shows
    /// whether the caret is where this composer follows it, and one read the word end
    /// (`UnseenWordEnd`). Every later step of the key reuses both (N3). nil: handle the key as
    /// usual.
    mutating func endWordBeforeKey(
        _ scalar: Unicode.Scalar, engine: inout VietEngine, client: some InPlaceClient
    ) -> Outcome? {
        guard wordEndDelivery != .given, engine.isComposing, !readUnavailable,
            tracker.coordinates == .document,
            let followed = tracker.followed.caret, wouldChangeNewWord(scalar, engine: engine)
        else { return nil }
        // A withheld Return and the ⌫ after it leave the caret where it was before both.
        let selection = askSelection(client: client) { composer, answer in
            composer.unseenEnd(at: answer, (engine, .character(scalar)), client: client) != nil
        }
        guard selection.length == 0, selection.location != NSNotFound,
            selection.location > followed
        else { return nil }
        learnAnswers(of: client)
        guard let text = readOnce(before: selection.location, client: client),
            !isProvedLate(Array(text.utf16), at: selection, word: engine),
            let outcome = endWordAtUnseenBoundary(
                (engine, .character(scalar)), selection: selection,
                attempt: Attempt(
                    deleteCount: 0, selection: selection, predictedCaret: tracker.predictedCaret,
                    followedCaret: followed, insertedLength: 0),
                client: client), let unseenEnd = thisKey.wordAfterUnseenEnd
        else { return nil }
        beginWordAfterUnseenEnd(unseenEnd, key: scalar, result: outcome, engine: &engine)
        return outcome
    }

    /// The text read is the word from before some of the latest edits (D11 "App trả lời chậm"),
    /// such as a ⌫ not applied yet: a caret ahead of the followed one shows no unseen word end.
    private func isProvedLate(_ read: [UInt16], at selection: NSRange, word: VietEngine) -> Bool {
        guard word.lastShown != nil else { return false }
        let shown = word.shown
        return tracker.rebuild(
            read.suffix(Self.readLength), at: selection, inWord: true,
            accept: { Self.word(in: $0) == shown }) != nil
    }

    /// Had a new word begun at this key, or at any key typed at the caret since the app's last
    /// answer, this key would change its letters. An answer clears the keys before it, so each
    /// place where a word may have begun is asked about once.
    private func wouldChangeNewWord(_ scalar: Unicode.Scalar, engine: VietEngine) -> Bool {
        let options = engine.options
        guard
            Self.isMarkKey(scalar, method: options.inputMethod)
                || options.advanced == .consonantShortcuts && VietEngine.endsWord(scalar)  // D21
        else { return false }
        var word = VietEngine(options: options)
        if word.handle(scalar) != .passThrough { return true }
        var unanswered = thisKey.typedSinceAnswer.units.count
        for start in thisKey.keysAtCaret.indices.reversed() {
            unanswered -= thisKey.keysAtCaret[start].typed.count
            guard unanswered >= 0 else { return false }
            word = VietEngine(options: options)
            for key in thisKey.keysAtCaret[start...] { _ = word.handle(key.key) }
            if word.handle(scalar) != .passThrough { return true }
        }
        return false
    }

    /// The engine goes on with the word after an unseen word end, the key applied; the word
    /// state that belonged to the word before it is dropped.
    mutating func beginWordAfterUnseenEnd(
        _ unseenEnd: UnseenWordEnd, key: Unicode.Scalar, result: Outcome,
        engine: inout VietEngine
    ) {
        continueAfterUnseenEnd(unseenEnd, engine: &engine)
        if !engine.isComposing {
            let wordBefore = unseenEnd.engineBeforeKey.shown
            noteWordEnded(
                by: key, action: unseenEnd.action, result: result, word: wordBefore,
                tracked: !wordBefore.isEmpty, engineBefore: unseenEnd.engineBeforeKey)
        }
    }

    /// The engine takes the word after an unseen word end; what belonged to the word before it
    /// is dropped.
    mutating func continueAfterUnseenEnd(_ unseenEnd: UnseenWordEnd, engine: inout VietEngine) {
        engine = unseenEnd.engine
        wordState.checkedLockedWord = false
        wordState.backspace = nil
        wordState.passThroughWord = unseenEnd.passedThrough
        lastKey.restoredDouble = nil
        lastKey.restoredWord = nil
        lastKey.produced = nil
    }
}
