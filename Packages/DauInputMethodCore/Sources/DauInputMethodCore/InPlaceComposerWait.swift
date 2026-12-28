import DauEngine
import Foundation

/// What a key asks the client, and the wait for a key the app has not applied yet (N3).
extension InPlaceComposer {
    /// A key less than this after a ⌫, a key over a selection or a key that moves the caret
    /// may wait for the app to apply it (N3 "Ngoại lệ sau ⌫ chưa áp", "Ngoại lệ gõ đè vùng
    /// chọn", "Ngoại lệ sau phím di chuyển chưa áp"): as long as a page busy at D13's second level
    /// holds a key. Only an answer from before that key makes an armed key wait.
    static let backspaceWaitWindow: TimeInterval = 0.3
    /// The longest a key waits, its asks included (N3). A timed wait, as IMK has no API that
    /// tells whether a key is still queued in the app (IMKCapabilities.md 4.1).
    static let backspaceWaitLimit: TimeInterval = 0.02
    /// The pause between two asks: about what Safari takes to apply the ⌫ after its first answer
    /// (docs/internal/research/LateAnswerFixes.md section 5.4), so most waits ask once more.
    static let backspaceWaitStep: TimeInterval = 0.002

    /// A key that went to the app: the app's answer while it still holds the key, and once
    /// it has applied it (nil: any other answer, where the key's effect is the app's).
    ///
    /// For a run of move keys, `pending` is the caret before the first one. WebKit sends the
    /// page one key at a time, so an answer may show only the first keys of the run
    /// (`docs/internal/research/LateAnswerFixes.md` 5.1).
    struct KeyNotApplied {
        var pending: NSRange
        var applied: NSRange?
        /// Move keys in the run; 0 for a ⌫ or a key over a selection.
        var moves = 0
        /// The sum of the run's steps when every key is a `KeyRoute.step`, else nil.
        var steps: Int?

        /// The run of move keys `self` ends, followed by `route`; a key with no run starts one
        /// at `caret`, or none when the caret is not followed.
        static func run(_ run: KeyNotApplied?, then route: KeyRoute, caret: Int?) -> KeyNotApplied?
        {
            var step: Int?
            if case .step(let s) = route { step = s }
            guard
                var next = run
                    ?? caret.map({
                        KeyNotApplied(pending: NSRange(location: $0, length: 0), steps: 0)
                    })
            else { return nil }
            next.moves += 1
            next.steps = next.steps.flatMap { sum in step.map { sum + $0 } }
            next.applied = next.steps.map {
                NSRange(location: next.pending.location + $0, length: 0)
            }
            return next
        }

        /// The app has applied the keys: for a run of steps, the caret at the run's end; for a
        /// ⌫, a key over a selection, one move key or another run, any answer other than
        /// `pending`. Only a run of steps says where the caret ends, so only it can tell the
        /// first keys applied from all of them; another run waits as one key, or it would wait
        /// the whole limit in every app that applies keys at once.
        func isApplied(_ answer: NSRange) -> Bool {
            guard moves > 1, let applied else { return answer != pending }
            return answer == applied
        }
    }

    /// What waiting for a ⌫ did on this key (Debug perf log, tests).
    public struct BackspaceWait: Equatable {
        /// `selectedRange` asks after the first.
        public internal(set) var asks: Int
        /// Seconds from the first pause to the end of the last ask (`waitClock`).
        var waited: TimeInterval
        /// The app answered with the key applied; false: the limit ran out, or it answered some
        /// other position, taken as is.
        public internal(set) var applied: Bool
    }

    /// Arms the wait of N3 "Ngoại lệ sau ⌫ chưa áp" when this key came less than
    /// `backspaceWaitWindow` after a ⌫ whose deleted text the tracker still holds at the
    /// followed caret, after a key over a selection ("Ngoại lệ gõ đè vùng chọn"), or after a
    /// key that moved the caret from the followed one ("Ngoại lệ sau phím di chuyển chưa áp"). The
    /// key's first `selectedRange` disarms it.
    mutating func armBackspaceWait(sinceLast: TimeInterval?) {
        guard let sinceLast, sinceLast >= 0, sinceLast < Self.backspaceWaitWindow,
            !activation.answersStillWhileWaiting
        else { return }
        let previous = thisKey.previous
        if let move = previous.moveNotApplied {
            thisKey.armedWait = move
        } else if let overtype = previous.overtypeNotApplied {
            thisKey.armedWait = overtype
        } else if let pending = previous.caretBeforeDeletion,
            let caret = tracker.followed.caret, tracker.caretBeforeDeletion == pending
        {
            thisKey.armedWait = KeyNotApplied(
                pending: NSRange(location: pending, length: 0),
                applied: NSRange(location: caret, length: 0))
        }
    }

    // MARK: - Client calls

    /// The client's `selectedRange`, the only way in-place mode asks for it: an unusable
    /// answer is NSNotFound from here on (D18).
    static func selectedRange(of client: some InPlaceClient) -> NSRange {
        ClientRange.sanitized(client.selectedRange())
    }

    /// The client's answer, with the range of a replacement it is still applying read as the
    /// caret before that replacement (`CursorTracker.caretBeforeReplacing`).
    mutating func currentAnswer(of client: some InPlaceClient) -> NSRange {
        let answer = Self.selectedRange(of: client)
        if answer.length > 0, tracker.followed.caret != nil { learnAnswers(of: client) }
        return noteAnswer(answer)
    }

    mutating func noteAnswer(_ answer: NSRange) -> NSRange {
        thisKey.answer = answer
        wordState.typedSinceAnswer.answered(
            atFollowedCaret: answer.length == 0 && answer.location == tracker.followed.caret)
        guard let caret = tracker.caretBeforeReplacing(answer) else { return answer }
        thisKey.answeredMidReplacement = true
        return NSRange(location: caret, length: 0)
    }

    /// The key's `selectedRange`, waiting for a ⌫ the app has not applied yet when armed
    /// (N3 "Ngoại lệ sau ⌫ chưa áp"; `docs/internal/Architecture.md`, "Chờ ⌫ chưa áp").
    ///
    /// An answer at the caret before that ⌫ cannot tell Safari, which still holds the ⌫ in
    /// WebKit's key queue, from Chrome, whose cache answers late with the ⌫ already queued
    /// ahead in the page. So it asks again every `backspaceWaitStep` until the answer moves
    /// or `backspaceWaitLimit` passes, then goes on with the latest answer. A later step of the
    /// key gets the same answer without asking. `isSettled`: the first answer is right as it is,
    /// although it is the caret before that ⌫.
    mutating func askSelection(
        client: some InPlaceClient,
        isSettled: (inout InPlaceComposer, NSRange) -> Bool = { _, _ in false }
    ) -> NSRange {
        if let selection = thisKey.selection { return selection }
        let answer = askOrWait(client: client, isSettled: isSettled)
        thisKey.selection = answer
        return answer
    }

    private mutating func askOrWait(
        client: some InPlaceClient, isSettled: (inout InPlaceComposer, NSRange) -> Bool
    ) -> NSRange {
        var answer = currentAnswer(of: client)
        guard let wait = thisKey.armedWait else { return answer }
        thisKey.armedWait = nil
        let pending = wait.pending
        // A run of steps may answer with only its first keys applied.
        guard !wait.isApplied(answer), !isSettled(&self, answer) else { return answer }
        // The limit counts the time of the asks too, from the client's clock.
        let start = client.waitClock
        var asks = 0
        while client.waitClock - start < Self.backspaceWaitLimit {
            client.pause(Self.backspaceWaitStep)
            asks += 1
            answer = currentAnswer(of: client)
            if wait.isApplied(answer) { break }
        }
        let applied =
            wait.moves > 0
            ? wait.isApplied(answer)
            : wait.applied.map { answer == $0 } ?? (answer != pending)
        thisKey.wait = BackspaceWait(asks: asks, waited: client.waitClock - start, applied: applied)
        // Only a key known to change the answer tells: a move key may leave the caret where it was.
        if answer == pending, wait.applied != nil, wait.moves == 0 {
            activation.answersStillWhileWaiting = true
        }
        return answer
    }

    /// One read of up to `readLength` UTF-16 units before `location` (D11, D20). nil: the
    /// client gave no text (counted, `failedReadLimit`), or text of another length, which
    /// means the range split a surrogate pair or the client answered another range
    /// (IMKInputSession.h; D18).
    mutating func readBefore(
        _ location: Int, length: Int = InPlaceComposer.readLength, client: some InPlaceClient
    ) -> String? {
        let count = min(location, length)
        guard count > 0 else { return "" }
        guard let text = client.text(in: NSRange(location: location - count, length: count)) else {
            readFailed()
            return nil
        }
        readGaveText()
        return text.utf16.count == count ? text : nil
    }

    /// `readBefore`, once per key for one location (N3). With the caret ahead of the followed one
    /// the read is longer (`readForWordEnd`), and its end is what the other checks take.
    mutating func readOnce(before location: Int, client: some InPlaceClient) -> String? {
        if let read = thisKey.read, read.location == location { return read.end }
        let read = Read(
            location: location, text: readForWordEnd(before: location, client: client))
        thisKey.read = read
        return read.end
    }

    /// `readOnce` for a key that only looks at the text: the reads of D11 and D20 alone count for
    /// `failedReadLimit`.
    mutating func readUncounted(before location: Int, client: some InPlaceClient) -> String? {
        let failedReads = activation.failedReads
        defer { activation.failedReads = failedReads }
        return readOnce(before: location, client: client)
    }

    /// `readBefore`, or what a step before of this key read there (N3).
    mutating func readUnlessRead(before location: Int, client: some InPlaceClient) -> String? {
        guard let read = thisKey.read, read.location == location else {
            return readBefore(location, client: client)
        }
        return read.end
    }

    /// The text before `location`: `readLength` units, and in a document as many more as the caret
    /// is ahead of the followed one, at most `UnseenWordEnd.unseenLimit`.
    mutating func readForWordEnd(before location: Int, client: some InPlaceClient) -> String? {
        let followed = tracker.coordinates == .document ? tracker.followed.caret : nil
        let unseen = max(0, location - (followed ?? location))
        return readBefore(
            location, length: Self.readLength + min(unseen, UnseenWordEnd.unseenLimit),
            client: client)
    }

    /// The word at the end of `units`, precomposed, as the engine holds it.
    static func word(in units: [UInt16]) -> [Unicode.Scalar] {
        trailingWord(String(decoding: units, as: UTF16.self).precomposedStringWithCanonicalMapping)
    }

    /// Inserts a character the engine leaves as typed at the caret (N3, "Vì sao Dấu tự chèn
    /// ký tự"); whether the key is consumed. The caller records the edit in `tracker`.
    mutating func typeCharacter(_ scalar: Unicode.Scalar, client: some InPlaceClient)
        -> Bool
    {
        prepareToTypeAtCaret(client: client)
        wordState.typedSinceAnswer.append(String(Character(scalar)))
        client.insertText(
            String(Character(scalar)),
            replacementRange: NSRange(location: NSNotFound, length: NSNotFound))
        return true
    }

    /// Text typed at the caret asks nothing (N3) but in three cases, with one `selectedRange`.
    /// When armed it waits as `askSelection` does: a ⌫ still queued in WebKit behind it would
    /// delete the text instead. After a shortcut with no caret followed, in a client that gives
    /// positions (D18), the answer anchors the caret (D11 "Sau phím tắt"). So does the first text
    /// after a reset that no D20 read came before, in an app that may withhold Return
    /// (`WordEndDelivery`): with no caret followed, no missed word end would show.
    private mutating func prepareToTypeAtCaret(client: some InPlaceClient) {
        let anchorsForWordEnds =
            (!wordState.askedForAnchor || wordState.anchorsAfterBackspace)
            && wordEndDelivery != .given
        let anchors =
            (activation.shortcutSinceAnswer != nil || anchorsForWordEnds)
            && tracker.followed.caret == nil
            && !readUnavailable
        guard thisKey.armedWait != nil || anchors else { return }
        let answer = askSelection(client: client)
        guard anchors else { return }
        let shortcut = activation.shortcutSinceAnswer
        wordState.askedForAnchor = true
        wordState.anchorsAfterBackspace = false
        activation.shortcutSinceAnswer = nil
        guard answer.length == 0, answer.location != NSNotFound, answer.location >= 0 else {
            return
        }
        tracker.anchorUnread(at: answer.location, afterShortcut: shortcut != nil)
        if shortcut == .mayLeaveField { tracker.countDocumentAsEmpty() }
    }

    /// Inserts at the current selection without asking where it is (deleteCount 0).
    mutating func insertAtCursor(_ insert: TextBuffer, client: some InPlaceClient) {
        prepareToTypeAtCaret(client: client)
        let text = insert.description
        client.insertText(text, replacementRange: NSRange(location: NSNotFound, length: NSNotFound))
        wordState.typedSinceAnswer.append(text)
        tracker.didInsertAtCursor(text)
    }
}
