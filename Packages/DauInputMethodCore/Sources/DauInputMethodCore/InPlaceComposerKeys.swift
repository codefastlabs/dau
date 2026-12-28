import DauEngine
import DauShared
import Foundation

/// The path of one key: what each kind of key does to the word being typed.
extension InPlaceComposer {
    // MARK: - Keys

    /// ⌘, ⌃ or ⌥ went up with no key reaching the input method (`UnseenShortcut`): the app may
    /// have run a shortcut itself (⌘A in TextEdit, ⌃W in Terminal). One `selectedRange` (D11 "Sau
    /// phím tắt") tells. A caret with no selection keeps the word (the modifier pressed alone, a
    /// system shortcut) when it is the caret this composer follows, or when it follows none, or when
    /// the ⌫ before it deleted nothing; any other answer is handled as a shortcut key.
    public mutating func unseenShortcut(
        time: TimeInterval?, engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome {
        if wordState.commitPending { reset(engine: &engine) }
        wordState.lookedAtCommandDown = false
        let answer = Self.selectedRange(of: client)
        // What the key before this read is from before the app acted on it.
        thisKey.read = nil
        if let sent = lastKey.sentBackspace,
            takeBack(sent, answered: answer, engine: &engine, client: client)
        {
            lastKey = sent.previous
            return Outcome(kind: .shortcutKept)
        }
        let followed = tracker.predictedCaret ?? tracker.followed.caret
        if answer.location != NSNotFound, answer.length == 0,
            followed == nil || followed == answer.location
        {
            return Outcome(kind: .shortcutKept)
        }
        // Whitespace after the word is the shortcut's own (⌘V): `commandDown` looked before it.
        engine.reset()
        return handle(.ignore, time: time, engine: &engine, client: client)
    }

    /// The field that has the focus now handles this key: it answers for itself once the key
    /// changes its text or caret.
    private mutating func noteFieldHadKey() {
        if activation.shortcutSinceAnswer == .mayLeaveField {
            activation.shortcutSinceAnswer = .other
        }
    }

    /// The key just handled, which only reset, may move the focus (`KeyRouter.focusEffect`).
    public mutating func noteFieldMayBeLeft() { activation.shortcutSinceAnswer = .mayLeaveField }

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

    /// Types the characters held after a ⌘ shortcut the app had not run yet (`ModifierCopies`) in
    /// one insertion at the caret, which the app places after the shortcut's command (D11 "Bản sao
    /// phím bổ trợ"). They start a new word without the D20 read, as the app still answers with its
    /// state before the shortcut. The caret stays unfollowed, as after the shortcut.
    public mutating func typeHeld(
        _ keys: [Unicode.Scalar], engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome {
        if wordState.commitPending { reset(engine: &engine) }
        var text: [Unicode.Scalar] = []
        for key in keys {
            switch engine.handle(key) {
            case .passThrough:
                text.append(key)
            case .replace(let deleteCount, let insert):
                text.removeLast(min(deleteCount, text.count))
                text += Array(insert)
            }
        }
        guard !text.isEmpty else { return Outcome(kind: .heldTyped) }
        let typed = String(String.UnicodeScalarView(text))
        wordState.typedSinceAnswer.append(typed)
        noteFieldHadKey()
        client.insertText(
            typed, replacementRange: NSRange(location: NSNotFound, length: NSNotFound))
        return Outcome(consumed: true, kind: .heldTyped)
    }

    /// One key in in-place mode. `time` is the event's timestamp (nil if unknown). `isRepeat`: the
    /// key is held down.
    public mutating func handle(
        _ route: KeyRoute, time: TimeInterval?, isRepeat: Bool = false, engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome {
        if wordState.commitPending { reset(engine: &engine) }
        #if DEBUG
            // Feed the key to the unseeded shadow before the real engine changes.
            if shadow != nil {
                if case .character(let c) = route, engine.isComposing {
                    _ = shadow?.handle(c)
                } else {
                    shadow = nil
                }
            }
            var outcome = handleTracked(
                route, time: time, isRepeat: isRepeat, engine: &engine, client: client)
            if outcome.typedWordRead?.seeded == true, let plain = pendingShadow {
                shadow = plain
                shadowPrefix = lastSeededWord
            }
            pendingShadow = nil
            if let shadow, engine.isComposing, engine.lastShown != nil {
                outcome.seedDiffers = engine.shown != shadowPrefix + shadow.shown
            } else {
                self.shadow = nil
            }
            if outcome.typedWordRead == nil, let checked = thisKey.lockedWordCheck {
                (outcome.typedWordRead, outcome.typedWordReadProof) = checked
            }
            outcome.backspaceWait = thisKey.wait
            outcome.backspaceTarget = thisKey.backspaceTarget
            outcome.tookBackBackspace = thisKey.tookBackBackspace
            outcome.answersAtOnce = activation.answersAtOnce
            outcome.held = heldAfterKey
            outcome.answeredMidReplacement = thisKey.answeredMidReplacement
            outcome.fieldProbe = thisKey.probe
            outcome.fieldClassification = activation.field.classification
            return outcome
        #else
            var outcome = handleTracked(
                route, time: time, isRepeat: isRepeat, engine: &engine, client: client)
            outcome.backspaceWait = thisKey.wait
            outcome.backspaceTarget = thisKey.backspaceTarget
            outcome.tookBackBackspace = thisKey.tookBackBackspace
            outcome.answersAtOnce = activation.answersAtOnce
            outcome.held = heldAfterKey
            outcome.answeredMidReplacement = thisKey.answeredMidReplacement
            outcome.fieldProbe = thisKey.probe
            outcome.fieldClassification = activation.field.classification
            return outcome
        #endif
    }

    private var heldAfterKey: HeldCheck {
        var check = thisKey.held
        check.inHeldText = tracker.coordinates == .heldText
        check.length = check.inHeldText ? tracker.followed.caret : nil
        return check
    }

    /// `handleKey`, then whether the key undid a mark by a double key (`wordState.undidMarkLetters`).
    private mutating func handleTracked(
        _ route: KeyRoute, time: TimeInterval?, isRepeat: Bool, engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome {
        thisKey = KeyState(route, after: lastKey, in: wordState)
        thisKey.isRepeat = isRepeat
        takeBackSpentBackspace(before: route, engine: &engine, client: client)
        lastKey = LastKey()
        var shownBefore: [Unicode.Scalar]?
        if case .character = route, engine.lastShown != nil { shownBefore = engine.shown }
        // A new word.
        if case .character = route, !engine.isComposing { wordState.undidMarkLetters = nil }
        let outcome = handleKey(route, time: time, engine: &engine, client: client)
        if case .character(let key) = route, engine.lastShown != nil,
            let prior = shownBefore ?? thisKey.seededWord,
            Self.undidMark(before: prior, after: engine.shown, key: key)
        {
            wordState.undidMarkLetters = engine.shown.count
        }
        if case .backspace = route, let letters = wordState.undidMarkLetters,
            engine.shown.count < letters
        {
            wordState.undidMarkLetters = nil
        }
        return outcome
    }

    private mutating func handleKey(
        _ route: KeyRoute, time: TimeInterval?, engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome {
        let settled = isSettled(at: time)
        let sinceLast: TimeInterval? = time.flatMap { t in activation.lastEventTime.map { t - $0 } }
        if let time { activation.lastEventTime = time }
        switch route {
        case .character: break
        default: noteFieldHadKey()
        }
        switch route {
        // `endWordBeforeUnseenEnd` reads both, then `reset` clears them.
        case .ignore, .move, .step: break
        // `endWordBeforeBackspace` reads `keysAtCaret`, and `handleBackspace` sets it.
        case .backspace: wordState.lookedAtCommandDown = false
        default:
            wordState.keysAtCaret = []
            wordState.lookedAtCommandDown = false
        }
        tracker.lateness.keyInBurst = !settled
        if !settled { wordState.anchorsAfterBackspace = false }
        if let sinceLast, sinceLast >= Self.backspaceWaitWindow { noteAppCaughtUp() }
        armBackspaceWait(sinceLast: sinceLast)

        switch route {
        case .ignore:
            // D4: shortcuts, Esc only reset; nothing is restored but a word that ended before.
            let ended = endWordBeforeUnseenEnd(engine: engine, client: client)
            reset(engine: &engine)
            activation.shortcutSinceAnswer = .other
            return ended ?? Outcome(kind: .reset)
        case .move, .step:
            // D4, as `ignore`. The app may apply the key, and those before it in the run,
            // after this composer's next call.
            let ended = endWordBeforeUnseenEnd(engine: engine, client: client)
            let caret = tracker.followed.caret
            reset(engine: &engine)
            lastKey.moveNotApplied = KeyNotApplied.run(
                thisKey.previous.moveNotApplied, then: route, caret: caret)
            return ended ?? Outcome(kind: .reset)
        case .backspace:
            var ended: Outcome?
            let sent = stateBeforeBackspace(engine: engine, client: client)
            if engine.isComposing {
                let (target, answer) = askBeforeBackspace(in: engine, client: client)
                thisKey.backspaceTarget = target
                switch target {
                case .letter: break
                case .suggestion:
                    // The word stays, and so does what the key before this one left.
                    lastKey = thisKey.previous
                    return Outcome()
                case .unknown:
                    ended = endWordBeforeBackspace(
                        answered: answer, engine: &engine, client: client)
                }
                lastKey.backspaceAnswer = answer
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
        case .endWord:
            wordEndDelivery.noteGiven()
            settleBackspace(before: .wordEnd, engine: &engine, client: client)
            if let retype = thisKey.previous.firstRetypedKey, retype.typed == 0,
                showsRetyped(retype, engine: engine)
            {
                return endTakenBack(retype, engine: &engine, client: client)
            }
            return handleEndWord(engine: &engine, client: client)
        case .character(let scalar):
            settleBackspace(before: .character(scalar), engine: &engine, client: client)
            if let outcome = fullStop(settled: settled, sinceLast: sinceLast, client: client) {
                return outcome
            }
            let outcome = handleCharacter(
                scalar, settled: settled, engine: &engine, client: client)
            lastKey.typedSpace = scalar == " " && outcome.consumed
            return outcome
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
        let ended = endWordBeforeUnseenEnd(
            engine: engine, endingBefore: wordState.keysAtCaret.last?.engineBefore,
            answered: (answered, thisKey.read), client: client)
        guard let after = thisKey.wordAfterUnseenEnd else { return nil }
        thisKey.keysAtCaret = []
        continueAfterUnseenEnd(after, engine: &engine)
        return ended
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
        wordState.backspace = engine.isComposing ? thisKey.backspaceTarget : nil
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

    /// Return, Tab, keypad Enter: restore the word if needed (D4), then let the app handle
    /// the key, whose effect is unknown (Tab may focus another field). A field that selects
    /// then types would run the key on the selection and drop the restored word, so there
    /// the word stays as shown (`FieldReplacement`).
    private mutating func handleEndWord(engine: inout VietEngine, client: some InPlaceClient)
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

    private mutating func handleCharacter(
        _ scalar: Unicode.Scalar, settled: Bool, engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome {
        if let retype = thisKey.firstRetypedKey, showsRetyped(retype, engine: engine) {
            if retype.typed == 0, let double = retype.double,
                let outcome = reapplyToRestoredDouble(
                    retype, double, scalar, engine: &engine, client: client)
            {
                return outcome
            }
            if retype.isRetyped(by: scalar),
                retype.typed > 0 || !Self.startsNewWord(scalar, after: retype.word),
                let outcome = retypeDeletedLetters(retype, scalar, engine: &engine, client: client)
            {
                return outcome
            }
            if retype.typed == 0 {
                return firstKeyAgain(retype, scalar, engine: &engine, client: client)
            }
        }
        if let outcome = endWordBeforeKey(scalar, engine: &engine, client: client) {
            return outcome
        }
        // D20 reads at any pace, keys in a burst included (D20, "Phạm vi").
        if !engine.isComposing, addMarksEnabled, wordState.before == .unknown, !readUnavailable {
            if Self.isMarkKey(scalar, method: engine.options.inputMethod) {
                return addMarks(scalar, letter: false, engine: &engine, client: client)
            }
            if Self.isLetter(scalar) {
                return addMarks(scalar, letter: true, engine: &engine, client: client)
            }
        }
        if engine.isSpellingLocked, !wordState.checkedLockedWord, !readUnavailable,
            settled || wordGoesOnPastKeysTypedSinceAnswer(engine),
            Self.isMarkKey(scalar, method: engine.options.inputMethod),
            let outcome = checkLockedWord(scalar, settled: settled, engine: &engine, client: client)
        {
            return outcome
        }
        var key = scalar
        if capitalizesSentences, !engine.isComposing, TextBeforeWord.uppercased(scalar) != nil {
            if wordState.textBefore.startsSentence == nil { readTextBefore(client: client) }
            key = sentenceCased(scalar)
        }
        return character(key, selection: nil, settled: settled, engine: &engine, client: client)
    }

    private func isSettled(at time: TimeInterval?) -> Bool {
        guard let time, let last = activation.lastEventTime else { return true }
        return time - last >= Self.settleInterval || time < last
    }

    /// Tone and transform keys of the typing method (D20 applies to both): Telex and
    /// Telex đơn giản s f r x j z a e o w d (any case, D34), VNI digits.
    static func isMarkKey(_ scalar: Unicode.Scalar, method: EngineOptions.InputMethod) -> Bool {
        let v = scalar.value
        switch method {
        case .vni:
            return v >= 0x30 && v <= 0x39
        case .telex, .simpleTelex:
            guard v < 0x80 else { return false }
            let lower = (v >= 0x41 && v <= 0x5A) ? v + 0x20 : v
            return "sfrxjzaeowd".unicodeScalars.contains { $0.value == lower }
        }
    }

    /// ASCII letters, any case.
    static func isLetter(_ scalar: Unicode.Scalar) -> Bool {
        let v = scalar.value
        return (v >= 0x41 && v <= 0x5A) || (v >= 0x61 && v <= 0x7A)
    }

    /// The engine's word is still a valid prefix (D30): not locked by spelling, and not past
    /// the longest syllable (D33: the engine tracks no letters, `lastShown` is nil).
    static func isValidPrefix(_ engine: VietEngine) -> Bool {
        !engine.isSpellingLocked && engine.lastShown != nil
    }

    /// A character with the engine's word (if any). `settled`: the previous key or click is
    /// old enough for a mismatch to re-sync from any text the app gives (D11).
    mutating func character(
        _ scalar: Unicode.Scalar, selection: NSRange?, settled: Bool = false,
        engine: inout VietEngine, client: some InPlaceClient
    ) -> Outcome {
        var result: Outcome
        let wordBefore = engine.isComposing ? engine.shown : nil
        // Consonant shortcuts (D21) also change the word at its end; a copy tells them from a
        // D4 restore (`producedWord`).
        let engineBefore: VietEngine? =
            engine.options.advanced == .consonantShortcuts && wordBefore != nil
            ? engine : nil
        let tracked = engine.lastShown != nil  // not D33's pass-through state
        let ending: VietEngine? = tracked && VietEngine.endsWord(scalar) ? engine : nil
        let passThroughBefore = tracked ? nil : wordState.passThroughWord
        wordState.passThroughWord = nil
        let engineAtKey = engine
        let action = engine.handle(scalar)
        switch action {
        case .passThrough:
            if let selection, Self.isOvertyped(selection) {
                result = passOverSelection(scalar, selection: selection)
            } else if let probed = probeFieldEarly(
                adding: TextBuffer([scalar]), word: wordBefore, engine: engine,
                keyOnWord: (engineAtKey, .character(scalar)), client: client)
            {
                result = probed
            } else {
                result = Outcome(consumed: typeCharacter(scalar, client: client))
                tracker.typedAtCaret(String(Character(scalar)))
                noteKeyAtCaret(
                    scalar, typed: String(Character(scalar)), engineAtKey: engineAtKey,
                    engine: engine)
            }
        case .replace(0, let insert) where selection == nil:
            if let probed = probeFieldEarly(
                adding: insert, word: wordBefore, engine: engine,
                keyOnWord: (engineAtKey, .character(scalar)), client: client)
            {
                result = probed
            } else {
                result = replace(deleteCount: 0, insert: insert, selection: nil, client: client)
                noteKeyAtCaret(
                    scalar, typed: insert.description, engineAtKey: engineAtKey, engine: engine)
            }
        case .replace(let deleteCount, let insert):
            result = replace(
                deleteCount: deleteCount, insert: insert, selection: selection, client: client,
                word: wordBefore, keyOnWord: tracked ? (engineAtKey, .character(scalar)) : nil)
            if result.kind == .insert {
                noteKeyAtCaret(
                    scalar, typed: insert.description, engineAtKey: engineAtKey, engine: engine)
            }
            if result.kind == .mismatch, !readUnavailable, let seen = result.attempt?.selection,
                settled || answerShowsKeysTypedSinceAnswer(seen, client: client),
                let resynced = resync(
                    scalar, at: seen, attempt: result.attempt, engine: &engine, client: client)
            {
                return resynced
            }
            if result.kind == .mismatch || result.kind == .unsupported {
                result.consumed = typeAlone(scalar, engine: &engine, client: client)
            }
        }
        if let unseenEnd = thisKey.wordAfterUnseenEnd {
            beginWordAfterUnseenEnd(unseenEnd, key: scalar, result: result, engine: &engine)
            return result
        }
        if engine.isComposing, engine.lastShown == nil {
            wordState.passThroughWord = Self.passThroughWord(
                after: scalar, action: action, word: tracked ? wordBefore : nil,
                before: passThroughBefore)
        }
        if !engine.isComposing {
            if !tracked, VietEngine.endsWord(scalar), engine.options.autoRestore,
                let passThroughBefore,
                !passThroughBefore.isEmpty
            {
                lastKey.restoredWord = RestoredWord(shown: passThroughBefore)
            }
            noteWordEnded(
                by: scalar, action: action, result: result, word: wordBefore, tracked: tracked,
                engineBefore: engineBefore)
            if result.kind != .mismatch, result.kind != .unsupported, let ending, let wordBefore {
                switch action {
                case .replace(let deleteCount, let insert):
                    lastKey.restoredDouble = Self.restoredDouble(
                        ending, word: wordBefore, deleteCount: deleteCount,
                        insert: Array(insert.dropLast()))
                    lastKey.restoredWord = Self.restoredWord(
                        ending, word: wordBefore, deleteCount: deleteCount,
                        insert: Array(insert.dropLast()))
                case .passThrough:
                    lastKey.restoredWord = Self.restoredWord(
                        ending, word: wordBefore, deleteCount: 0, insert: [])
                }
            }
        }
        return result
    }

    /// The key's answer is a selection the key replaces (N3 "Ngoại lệ gõ đè vùng chọn").
    static func isOvertyped(_ selection: NSRange) -> Bool {
        selection.location != NSNotFound && selection.location >= 0
            && selection.length != NSNotFound && selection.length > 0
    }

    /// N3 "Ngoại lệ gõ đè vùng chọn": the key goes to the app, which replaces the selection
    /// itself, and the next key waits for it as after a ⌫ (`askSelection`). The caret is
    /// followed from the selection's start for the late-answer proof (D11).
    private mutating func passOverSelection(_ scalar: Unicode.Scalar, selection: NSRange) -> Outcome
    {
        wordState.typedSinceAnswer.clear()
        let typed = String(Character(scalar))
        tracker.anchor(at: selection.location)
        tracker.typedAtCaret(typed)
        lastKey.overtypeNotApplied = KeyNotApplied(
            pending: selection,
            applied: NSRange(location: selection.location + typed.utf16.count, length: 0))
        return Outcome(consumed: false, kind: .overtype)
    }

    /// D11: the app's text is not what the engine thinks and nothing was sent for this key,
    /// so the key starts over alone; whether it is consumed. The caret is forgotten, so the
    /// tracker records nothing.
    mutating func typeAlone(
        _ scalar: Unicode.Scalar, engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Bool {
        reset(engine: &engine)
        switch engine.handle(scalar) {
        case .passThrough:
            return typeCharacter(scalar, client: client)
        case .replace(0, let insert):
            insertAtCursor(insert, client: client)
            return true
        case .replace:
            reset(engine: &engine)
            return typeCharacter(scalar, client: client)
        }
    }

    /// The key ended a word (or was punctuation with no word): it is now right before the
    /// caret, unless the replacement failed and nothing is known.
    mutating func noteWordEnded(
        by scalar: Unicode.Scalar, action: Action, result: Outcome,
        word wordBefore: [Unicode.Scalar]?, tracked: Bool,
        engineBefore: VietEngine?
    ) {
        let failed = result.kind == .mismatch || result.kind == .unsupported
        if failed { tracker.invalidate() } else { tracker.endWord() }
        wordState.before = failed ? .unknown : .noWord
        if failed {
            wordState.textBefore = TextBeforeWord()
        } else {
            // Past the longest word (D33) the engine holds no letters.
            let lettersKnown = tracked || wordBefore == nil
            noteTextBeforeNextWord(lettersKnown ? wordBefore ?? [] : nil, ending: scalar)
        }
        wordState.checkedLockedWord = false
        wordState.backspace = nil
        if !failed, tracked, wordState.undidMarkLetters == nil, let wordBefore,
            let word = Self.producedWord(
                wordBefore, ending: scalar, action: action, engineBefore: engineBefore)
        {
            lastKey.produced = ProducedWord(word: word)
        }
        wordState.undidMarkLetters = nil
    }
}
