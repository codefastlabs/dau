import DauEngine
import DauShared
import Foundation

/// What `InPlaceComposer` remembers, one struct for each moment it is forgotten: when the next key
/// begins (`KeyState`), after one key (`LastKey`), when the word is reset (`WordState`) and at the
/// next activation (`ActivationState`). Each is forgotten by assigning a new one, so a property
/// added here is cleared with the others.
extension InPlaceComposer {
    /// What one Backspace observed together: what it would delete and the client's answer.
    struct BackspaceObservation {
        let target: BackspaceTarget
        let answer: NSRange
    }

    /// What one key found out, for its later steps. A new one begins each key.
    struct KeyState {
        /// What the key before this one left.
        var previous = LastKey()
        /// The key, when it is a character.
        var character: Unicode.Scalar?
        /// The key is held down.
        var isRepeat = false

        // MARK: The word when this key began

        var typedSinceAnswer = TypedSinceAnswer()
        var keysAtCaret: [UnseenWordEnd.KeyAtCaret] = []
        var passThroughWord: [Unicode.Scalar]?

        // MARK: What the app answered

        /// The `selectedRange` answer, asked once and used by every step of the key
        /// (`askSelection`, N3).
        var selection: NSRange?
        /// The last raw `selectedRange` answer, before any replacement.
        var answer: NSRange?
        /// The answer was a replacement still being applied (`currentAnswer`).
        var answeredMidReplacement = false
        /// Set for the first `selectedRange` (`askSelection`): a key the app may not have
        /// applied yet.
        var armedWait: KeyNotApplied?
        var wait: BackspaceWait?
        /// The one read of this key (`readOnce`, N3).
        var read: Read?
        /// The key replaces text only because the word kept its keys at a ⌫ (`settleBackspace`).
        var replacesByKeysAfterBackspace = false
        /// The D20 read proved the app late (`answerForRead`): its selection is the followed
        /// caret, not the app's answer, and no answer on time (`replace`).
        var readProvedLate = false
        var held = HeldCheck()
        /// What this ⌫ in the word deletes, and the app's answer that tells (`askBeforeBackspace`).
        var backspace: BackspaceObservation?
        /// The ⌫ before this key deleted nothing (`takeBackSpentBackspace`).
        var tookBackBackspace = false
        #if DEBUG
            /// What `checkLockedWord` found where the text is not the engine's word.
            var lockedWordCheck: (TypedWordRead, TypedWordReadProof)?
        #endif

        // MARK: What the key did

        /// The word `seedWord` read (to tell a double key on it, D26).
        var seededWord: [Unicode.Scalar]?
        /// The word after an unseen word end that the replacement began (`UnseenWordEnd`).
        var wordAfterUnseenEnd: UnseenWordEnd?
        /// What the probe after the replacement showed; nil: no probe.
        var probe: FieldReplacement.Evidence?

        init() {}

        init(_ route: KeyRoute, after previous: LastKey, in word: WordState) {
            self.previous = previous
            typedSinceAnswer = word.typedSinceAnswer
            keysAtCaret = word.keysAtCaret
            passThroughWord = word.passThroughWord
            if case .character(let scalar) = route { character = scalar }
        }

        // MARK: What of `previous` a character may use. Looked up, not kept twice.

        /// The produced word to compare with (a key right after the one ⌫).
        var producedWord: [Unicode.Scalar]? {
            guard character != nil, let produced = previous.produced, produced.backspaced else {
                return nil
            }
            return produced.word
        }
        /// The released `LastKey.restoredDouble` the key may apply to.
        var restoredDouble: RestoredDouble? {
            guard character != nil, previous.restoredDouble?.released == true else { return nil }
            return previous.restoredDouble
        }
        /// The `LastKey.restoredWord` whose deleted letter the key types again.
        var restoredWord: RestoredWord? {
            guard let character, let restored = previous.restoredWord,
                restored.isRetyped(by: character)
            else { return nil }
            return restored
        }
        /// The `LastKey.firstRetypedKey` whose next deleted letter the key types again.
        var firstRetypedKey: FirstRetypedKey? {
            guard let character, let retype = previous.firstRetypedKey,
                retype.typed == 0 || retype.isRetyped(by: character)
            else { return nil }
            return retype
        }
    }

    /// The text the client gave before `location`.
    struct Read {
        let location: Int
        /// nil: the client gave none. With the caret ahead of the followed one it is longer than
        /// `readLength`, by the units an unseen word end is looked for in.
        let text: String?

        /// Its last `readLength` units.
        var end: String? {
            guard let text, text.utf16.count > InPlaceComposer.readLength else { return text }
            return String(decoding: text.utf16.suffix(InPlaceComposer.readLength), as: UTF16.self)
        }
    }

    /// What a key leaves for the very next one: a key takes it all, and a click, a reset or an
    /// activation in between drops it.
    struct LastKey {
        var produced: ProducedWord?
        var restoredDouble: RestoredDouble?
        var restoredWord: RestoredWord?
        var firstRetypedKey: FirstRetypedKey?
        /// The key was a ⌫ the app deletes itself, deleting text the tracker knows: where the
        /// caret was before it (`CursorTracker.caretBeforeDeletion`).
        var caretBeforeDeletion: Int?
        /// The key was this letter, the first of a sentence (`sentenceCased`), as typed.
        var sentenceLetter: Unicode.Scalar?
        /// The key was a ⌫ right after `sentenceLetter`.
        var deletedSentenceLetter: Unicode.Scalar?
        /// The key was a space this composer typed.
        var typedSpace = false
        /// The key was a ⌫ in the word: what the app answered before acting on it.
        var backspaceAnswer: NSRange?
        /// The key was a ⌫ in a field that answers at once (`takeBackSpentBackspace`).
        var sentBackspace: SentBackspace?
        /// The key overtyped a selection and went to the app (`passOverSelection`).
        var overtypeNotApplied: KeyNotApplied?
        /// The key moved the caret or the selection and went to the app (`KeyRoute.movesCaret`):
        /// the run of such keys it ends.
        var moveNotApplied: KeyNotApplied?
    }

    /// What is known of the word being typed and of the text before the caret, until `reset`.
    struct WordState {
        var before = Before.unknown
        /// Followed only while `capitalizesSentences`.
        var textBefore = TextBeforeWord()
        /// The word was already checked against the app's text (D11, once per word).
        var checkedLockedWord = false
        /// The word as the app shows it while the engine lets every key in unchanged (D33, D20
        /// exception (b)); nil when not known.
        var passThroughWord: [Unicode.Scalar]?
        /// A key of the word undid a mark by a double key (D26): the length of the word right
        /// after it, the last letter being the key's. While that letter is shown, the word is
        /// not remembered as `LastKey.produced`; a ⌫ that deletes it releases the engine's lock
        /// and clears this.
        var undidMarkLetters: Int?
        var typedSinceAnswer = TypedSinceAnswer()
        /// The last keys of the word, each typed at the caret right after the one before
        /// (`UnseenWordEnd`).
        var keysAtCaret: [UnseenWordEnd.KeyAtCaret] = []
        /// The caret was asked for to be followed (`prepareToTypeAtCaret`).
        var askedForAnchor = false
        /// ⌫ took the word away with no caret followed: the next text asks again, unless it comes
        /// so fast that the app may not have applied the ⌫.
        var anchorsAfterBackspace = false
        /// `commandDown` looked for an unseen word end and ⌘ is still down: whitespace found after
        /// that is a shortcut's own (⌘V).
        var lookedAtCommandDown = false
        /// A commit request waits for `endWordOnCommit` (`commitRequested`).
        var commitPending = false
        /// What the last ⌫ inside the word deleted, `letter` or `unknown`, until a key it matters
        /// to (`InPlaceComposer.settleBackspace`).
        var backspace: BackspaceTarget?
        /// When that ⌫ deleted a letter: how many edits (`CursorTracker.FollowedText.editsRecorded`)
        /// the app had applied then, or at a pause since (`noteAppCaughtUp`).
        var editsAppliedAtBackspace = 0
    }

    /// What precedes the caret while the engine has no word; a D20 read costs two client
    /// calls, so it is skipped when the answer is already known.
    enum Before: Equatable {
        /// Anything: start of a session, after a reset, after Backspace or Return/Tab.
        case unknown
        /// Not a letter: the last key was a word-ending character typed here, or a D20 read
        /// just found no word.
        case noWord
    }

    /// What is learnt of the client, until the next `activate`.
    struct ActivationState {
        /// Reads in a row that got no position or no text (D20, "Phạm vi").
        var failedReads = 0
        /// A read made only to tell a sentence start got no position or no text (`readTextBefore`).
        var hidesTextBefore = false
        /// Time of the previous key or click (`NSEvent.timestamp`, seconds).
        var lastEventTime: TimeInterval?
        /// A shortcut went to the app and no answer anchored the caret since
        /// (`prepareToTypeAtCaret`).
        var shortcutSinceAnswer: Shortcut?
        /// A wait for a key that changes the answer (⌫, a key over a selection) ran out with the
        /// same answer at every ask, so no key waits (N3 "Chỉ chờ khi có ích").
        var answersStillWhileWaiting = false
        var wordEndDelivery = WordEndDelivery.unknown
        /// How the client applies a replacement range.
        var field = FieldReplacement()
        /// `learnAnswers`; nil: not asked yet.
        var answers: FieldAnswers?
        /// A key that only added text at the caret was sent as a replacement to probe the field
        /// (`probeFieldEarly`); once per activation.
        var probedEarly = false
    }

    enum Shortcut {
        /// It may have moved the focus, and the field has had no key since (D20).
        case mayLeaveField
        case other
    }
}
