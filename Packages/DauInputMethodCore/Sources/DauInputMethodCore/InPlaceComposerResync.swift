import DauEngine
import Foundation

/// Starting over from the text of the app when it is not what the engine holds (D11).
extension InPlaceComposer {
    /// D11 "Dựng lại khi lệch": the text changed behind the engine's back. Seeds the engine
    /// with the word really before the caret, reusing the read `replace` made at the same
    /// answer (N3), and applies the key to it. nil: nothing to re-sync with; the engine is
    /// reset.
    mutating func resync(
        _ scalar: Unicode.Scalar, at seen: NSRange, attempt: Attempt?,
        engine: inout VietEngine, client: some InPlaceClient
    ) -> Outcome? {
        let earlier = thisKey.read?.location == seen.location ? thisKey.read : nil
        reset(engine: &engine)
        // A read that gave nothing usable is not made again for this key.
        if earlier == nil || earlier?.text != nil,
            var resynced = Self.asResync(
                seedWord(
                    scalar, selection: seen, engine: &engine, client: client,
                    alreadyRead: earlier?.end))
        {
            resynced.attempt = attempt
            return resynced
        }
        engine.reset()
        return nil
    }

    /// `showsKeysTypedSinceAnswer` on the text before `seen`, read once per key (N3): `replace`
    /// may have read it, and `resync` reuses it.
    mutating func answerShowsKeysTypedSinceAnswer(
        _ seen: NSRange, client: some InPlaceClient
    ) -> Bool {
        guard keysTypedSinceAnswer != nil, seen.length == 0, seen.location != NSNotFound,
            seen.location > 0
        else {
            return false
        }
        return readOnce(before: seen.location, client: client).map(showsKeysTypedSinceAnswer)
            ?? false
    }

    /// `read`, the text before an answer of the app, ends with a word that ends with every
    /// unit Dấu typed at the caret since the app's previous answer. The app applies edits in
    /// the order sent (D11 "Vì sao"), so an answer that shows the latest of them is not from
    /// an older text, and an edit Dấu never saw (⌘A) came before them.
    private func showsKeysTypedSinceAnswer(_ read: String) -> Bool {
        guard let typed = keysTypedSinceAnswer else { return false }
        let word = Self.word(in: Array(read.utf16))
        return word.count >= typed.count && word.suffix(typed.count).elementsEqual(typed)
    }

    /// The engine's word holds letters from before the app's last answer and ends with every
    /// unit typed at the caret since: an edit Dấu never saw may have dropped those letters,
    /// which only a read can show in a burst (D11 "Từ đã hết hợp lệ").
    func wordGoesOnPastKeysTypedSinceAnswer(_ engine: VietEngine) -> Bool {
        guard let typed = keysTypedSinceAnswer else { return false }
        let word = engine.shown
        return word.count > typed.count && word.suffix(typed.count).elementsEqual(typed)
    }

    /// `thisKey.typedSinceAnswer` as precomposed scalars; nil under two units, since Chromium's cache
    /// answers an older text followed by the unit inserted at the caret last (`CursorTracker.prove`,
    /// form (b)).
    private var keysTypedSinceAnswer: [Unicode.Scalar]? {
        let run = thisKey.typedSinceAnswer.run
        let typed = String(decoding: run, as: UTF16.self).precomposedStringWithCanonicalMapping
        return run.count >= 2 ? Array(typed.unicodeScalars) : nil
    }

    /// A seeded outcome relabelled as a D11 re-sync; nil when nothing was seeded.
    private static func asResync(_ seeded: Outcome?) -> Outcome? {
        guard var outcome = seeded, outcome.kind == .seed || outcome.kind == .seedPass else {
            return nil
        }
        outcome.kind = outcome.kind == .seed ? .resync : .resyncPass
        return outcome
    }

    // MARK: - D4 "Ranh giới từ không tới bộ gõ"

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

    // MARK: - D11 "Từ đã hết hợp lệ"

    /// On the first mark key of a word past valid (D30), reads the word before the caret once:
    /// if it is not the engine's word, starts over from the real text and applies the key.
    /// Such a word's keys ask nothing, so a text the app replaced without telling the input
    /// method (⌘A in Chrome's address bar) would otherwise go unnoticed. nil: handle the key
    /// as usual.
    mutating func checkLockedWord(
        _ scalar: Unicode.Scalar, settled: Bool, engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome? {
        wordState.checkedLockedWord = true
        let selection = askSelection(client: client)
        // A selection here is the app's (an autocomplete, text selected with a shortcut the
        // input method never saw): the word before it counts, the key replaces it either way.
        guard selection.location != NSNotFound, selection.length != NSNotFound,
            selection.location >= 0, selection.length >= 0
        else { return nil }
        learnAnswers(of: client)
        let read: String?
        if selection.location == 0 {
            read = nil
        } else {
            guard let text = readOnce(before: selection.location, client: client) else {
                return nil
            }
            read = text
        }
        if Self.endsWithWord(read.map { Array($0.utf16) } ?? [], engine.shown) {
            if tracker.followed.caret == nil, selection.length == 0 {
                tracker.anchor(at: selection.location)
                tracker.learnHeldText(read.map { Array($0.utf16) } ?? [], at: selection.location)
            }
            return nil
        }
        // The app may answer from before the last keys of this word.
        let shown = engine.shown
        #if DEBUG
            thisKey.lockedWordCheck = lockedWordCheck(
                read.map { Array($0.utf16) } ?? [], at: selection, word: shown)
        #endif
        if let read,
            tracker.rebuild(
                Array(read.utf16), at: selection, accept: { Self.word(in: $0) == shown }) != nil
                || answersAsAtLastBackspace(selection, word: engine, client: client)
        {
            return nil
        }
        if let read, case let units = Array(read.utf16),
            case .document(let field) = tracker.fieldShown(
                by: units, at: selection, heldLacking: nil, cacheForm: false),
            Self.endsWithWord(field.text, shown)
        {
            tracker.useDocumentCoordinates(caret: field.caret)
            thisKey.held.switched = .doc
            return nil
        }
        if read != nil,
            let outcome = endWordAtUnseenBoundary(
                (engine, .character(scalar)), selection: selection,
                attempt: Attempt(
                    deleteCount: 0, selection: selection, predictedCaret: tracker.predictedCaret,
                    followedCaret: tracker.followed.caret, insertedLength: 0),
                client: client), let unseenEnd = thisKey.wordAfterUnseenEnd
        {
            beginWordAfterUnseenEnd(unseenEnd, key: scalar, result: outcome, engine: &engine)
            return outcome
        }
        // In a burst the app may answer from an older text (D11 "Dựng lại khi lệch").
        guard settled || read.map(showsKeysTypedSinceAnswer) == true else { return nil }
        reset(engine: &engine)
        if let resynced = Self.asResync(
            seedWord(
                scalar, selection: selection, engine: &engine, client: client,
                alreadyRead: read, allowSelection: true))
        {
            return resynced
        }
        // Nothing to seed (no word, or one the engine cannot track): the key starts a word.
        engine.reset()
        var outcome = character(scalar, selection: selection, engine: &engine, client: client)
        if outcome.kind == .pass { outcome.kind = .resyncPass }
        return outcome
    }

    #if DEBUG
        /// The numbers of that check for the perf log, with how far behind an answer it did not take
        /// for late would be (`CursorTracker.LateProof.fitsPastLimits`).
        private func lockedWordCheck(
            _ read: [UInt16], at selection: NSRange, word: [Unicode.Scalar]
        ) -> (TypedWordRead, TypedWordReadProof) {
            let isWord = { Self.word(in: $0) == word }
            var proof = tracker.prove(read, at: selection, accept: isWord)
            if proof.text == nil {
                let further = tracker.prove(read, at: selection, cacheForm: true, accept: isWord)
                if further.text != nil || further.fitsPastLimits {
                    (proof.edits, proof.form, proof.rejected) = (
                        further.edits, further.form, .limit
                    )
                }
            }
            let typed = tracker.followed.typedBeforeCaret
            var check = TypedWordReadProof(
                selection: selection, followedCaret: tracker.followed.caret,
                editsSinceOnTimeAnswer: tracker.lateness.editsSinceOnTimeAnswer,
                editsInBurst: tracker.lateness.editsInBurst,
                keyInBurst: tracker.lateness.keyInBurst)
            check.proof = proof
            check.readUnits = read.count
            check.unitsAsTyped =
                zip(read.reversed(), typed.reversed()).prefix { $0 == $1 }.count
            return (TypedWordRead(trigger: .locked, seeded: false), check)
        }
    #endif
}
