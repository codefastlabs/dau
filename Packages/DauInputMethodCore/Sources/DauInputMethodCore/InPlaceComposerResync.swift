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
