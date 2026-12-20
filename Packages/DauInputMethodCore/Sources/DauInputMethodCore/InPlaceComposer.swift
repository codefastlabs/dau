import DauEngine
import Foundation

/// The client calls in-place mode makes: `IMKTextInput` in the input method (through a
/// timing wrapper), a scripted fake document in the unit tests.
public protocol InPlaceClient {
    func selectedRange() -> NSRange
    /// Plain text of `range` (`attributedSubstring(from:)`), or nil if the client gives none.
    func text(in range: NSRange) -> String?
    func insertText(_ text: String, replacementRange: NSRange)
    /// Waits `seconds` before the next call: the input method sleeps, a fake moves its clock.
    func pause(_ seconds: TimeInterval)
    /// Seconds on a clock that runs while the input method waits (`backspaceWaitLimit`).
    /// No default: a fake that kept the real clock would really sleep in a test.
    var waitClock: TimeInterval { get }
    /// `selectedRange` asked right after a replacement to classify the field
    /// (`FieldReplacement`), so a client can time it apart from the key's own ask.
    func selectedRangeAfterReplacement() -> NSRange
}

extension InPlaceClient {
    public func selectedRangeAfterReplacement() -> NSRange { selectedRange() }
}

/// In-place mode (D11): the word being typed is replaced in the document with one
/// `insertText(_:replacementRange:)` per key, at the position `selectedRange` gives.
///
/// Which key asks the client what is set by N3 and tabled in `docs/internal/Architecture.md`,
/// "Vị trí thay chữ". A field that ignores `replacementRange` gets the same calls as any
/// field (D43).
public struct InPlaceComposer {
    /// D20 on (`DauSettings.addMarksToTypedWords`). Set from the shared settings at
    /// activation and on change, never read per key from the store.
    public var addMarksEnabled = true

    public init() {}

    /// What precedes the caret while the engine has no word; a D20 read costs two client
    /// calls, so it is skipped when the answer is already known.
    enum Before: Equatable {
        /// Anything: start of a session, after a reset, after Backspace or Return/Tab.
        case unknown
        /// Not a letter: the last key was a word-ending character typed here, or a D20 read
        /// just found no word.
        case noWord
    }

    private(set) var tracker = CursorTracker()
    private(set) var before = Before.unknown
    /// Reads in a row that got no position or no text (D20, "Phạm vi").
    private var failedReads = 0
    /// Failed reads in a row after which nothing is read until the next `activate` (N3).
    /// One is not enough: an app may fail once and give text again.
    static let failedReadLimit = 2
    var readUnavailable: Bool { failedReads >= Self.failedReadLimit }

    private mutating func readFailed() { failedReads += 1 }
    private mutating func readGaveText() { failedReads = 0 }

    /// The current word was already checked against the app's text (D11, once per word).
    private var checkedLockedWord = false
    /// Time of the previous key or click on this client (`NSEvent.timestamp`, seconds).
    private var lastEventTime: TimeInterval?
    /// The read `replace` made at the app's answer this key, reused by the D11 re-sync so a
    /// key reads at most once (N3). `text` is nil when the client gave none.
    private var lateRead: (location: Int, text: String?)?
    /// This key's D20 read proved the app late (`answerForRead`): its selection is the
    /// followed caret, not the app's answer, and no answer on time (`replace`).
    private var readProvedLate = false

    /// A key less than this after a ⌫, a key over a selection or a key that moves the caret
    /// may wait for the app to apply it (N3 "Ngoại lệ sau ⌫ chưa áp", "Ngoại lệ gõ đè vùng
    /// chọn", "Ngoại lệ sau phím di chuyển chưa áp"). Not measured: it only bounds which keys
    /// are armed, and only an answer from before that key makes a key wait.
    static let backspaceWaitWindow: TimeInterval = 0.3
    /// The longest a key waits, its asks included (N3). A timed wait, as IMK has no API that
    /// tells whether a key is still queued in the app (IMKCapabilities.md 4.1).
    static let backspaceWaitLimit: TimeInterval = 0.02
    /// Short next to the time Safari takes to apply the ⌫ after the first answer; not measured.
    static let backspaceWaitStep: TimeInterval = 0.002

    /// The previous key was a ⌫ the app deletes itself, deleting text the tracker knows:
    /// where the caret was before it (`CursorTracker.caretBeforeDeletion`).
    private var caretBeforeLastDeletion: Int?
    /// The previous key overtyped a selection and went to the app (`passOverSelection`).
    private var overtypeNotApplied: KeyNotApplied?
    /// The previous key moved the caret or the selection and went to the app
    /// (`KeyRoute.movesCaret`): the run of such keys it ends.
    private var moveNotApplied: KeyNotApplied?
    /// `moveNotApplied` when this key began: a move key adds itself to that run.
    private var keyMoveRun: KeyNotApplied?
    /// A shortcut went to the app and no answer anchored the caret since (`prepareToTypeAtCaret`).
    private var shortcutSinceAnswer = false
    /// The units Dấu typed at the caret since the app's last `selectedRange` answer, with no
    /// other edit since (`keysTypedSinceAnswer`); `keyTypedSinceAnswer`: the same when this key began.
    private var typedSinceAnswer: [UInt16] = []
    private var keyTypedSinceAnswer: [UInt16] = []
    /// The last keys of the current word, each typed at the caret right after the one before
    /// (`UnseenWordEnd`); `keyKeysAtCaret`: the same when this key began.
    private var keysAtCaret: [UnseenWordEnd.KeyAtCaret] = []
    private var keyKeysAtCaret: [UnseenWordEnd.KeyAtCaret] = []
    /// The word after an unseen word end that this key's replacement began (`UnseenWordEnd`).
    private var keyWordAfterUnseenEnd: UnseenWordEnd?
    /// The answer of this key's D11 locked-word check, reused by its replacement (N3).
    private var lockedCheckSelection: NSRange?
    /// Set for the current key's first `selectedRange` (`askSelection`): a key the app may
    /// not have applied yet.
    private var armedBackspaceWait: KeyNotApplied?
    /// A wait for a key that changes the answer (⌫, a key over a selection) ran out with the
    /// same answer at every ask, so no key on this client waits until the next activation
    /// (N3 "Chỉ chờ khi có ích").
    private var answersStillWhileWaiting = false
    /// A commit request waits for `endWordOnCommit` (`commitRequested`).
    private var commitPending = false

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
    private var keyWait: BackspaceWait?
    /// This key's answer was a replacement still being applied (`currentAnswer`).
    private var answeredMidReplacement = false

    /// What the key's answer showed about held text (`CursorTracker.Coordinates.heldText`),
    /// and where the client's positions count from after the key (Debug perf log, tests).
    public struct HeldCheck: Equatable {
        enum Answer: String {
            /// The answer is where the tracker follows the caret.
            case now
            /// A state of the held text after one of the latest edits (`HeldMatch.form`).
            case before = "a"
            case cache = "b"
            /// The word being typed with other units of a word before it: followed from there.
            case anchor
            /// None of these.
            case none
        }
        enum Switch: String { case held, doc }
        var answer: Answer?
        /// Edits the answer lacked.
        var lacking: Int?
        var switched: Switch?
        var inHeldText = false
        /// The followed caret when in held text.
        var length: Int?

        /// Perf log fields, each with a leading space (numbers and fixed words, D8).
        public var logFields: String {
            " held=\(inHeldText ? 1 : 0) held_len=\(length ?? -1) held_match=\(answer?.rawValue ?? "-")"
                + " held_lag=\(lacking ?? -1) held_switch=\(switched?.rawValue ?? "-")"
        }
    }
    private var keyHeld = HeldCheck()

    /// How this client applies a replacement range; learnt until the next activation.
    private(set) var field = FieldReplacement()
    /// The last raw `selectedRange` answer of this key, before any replacement.
    private var keyAnswer: NSRange?
    /// What the probe after this key's replacement showed; nil: no probe.
    private var keyProbe: FieldReplacement.Evidence?
    /// A key that only added text at the caret was sent as a replacement to probe the field
    /// (`probeFieldEarly`); once per activation.
    private var probedEarly = false

    /// The last word this composer produced, as it was when a word-ending character typed
    /// here ended it (D20 "Từ hệ thống vừa sửa"). Lives for the next key, plus one ⌫ in
    /// between; not set for a word that D4 restored or that ends still showing the letter of
    /// a double key (D26).
    struct ProducedWord: Equatable {
        var word: [Unicode.Scalar]
        /// One ⌫ (over the word-ending character) came after the word.
        var backspaced = false
    }
    private(set) var produced: ProducedWord?
    /// The produced word the current key may compare with (a key right after the one ⌫).
    private var keyProduced: [Unicode.Scalar]?
    /// A key of the current word undid a mark by a double key (D26): the length of the word
    /// right after it, the last letter being the key's. While that letter is shown, the word
    /// is not remembered as `produced`; a ⌫ that deletes it releases the engine's lock and
    /// clears this.
    private var undidMarkLetters: Int?
    /// The word `seedWord` read for the current key (to tell a double key on it, D26).
    private var keySeededWord: [Unicode.Scalar]?

    /// D20 "Từ D4 vừa khôi phục sau gõ đúp": the engine just before a word end that dropped
    /// a double key's baseline (D4 "Mốc khôi phục"), followed through each ⌫ into the word
    /// the restore left. Lives until any other key or a reset.
    struct RestoredDouble {
        var composition: VietEngine
        /// The restored word as the app shows it, less what ⌫ deleted.
        var shown: [Unicode.Scalar]
        /// Word-ending characters still before the caret.
        var endings: Int
        /// `VietEngine.lettersThroughDroppedDouble` of `composition` at the word end.
        var letters: Int
        /// `VietEngine.droppedDouble` of `composition` at the word end.
        var double: (key: Unicode.Scalar, shown: [Unicode.Scalar])
        /// ⌫ deleted the double key's letter and nothing before it: the next key applies to
        /// `composition`. Deeper, the screen and `composition` no longer hold the same letters.
        /// The double key typed twice must show the word it left again: ⌫ over a letter that
        /// also held an earlier key's mark ("oroo" ⌫, the tone of r) loses that key.
        var released: Bool {
            guard endings == 0, composition.shown.count == letters - 1 else { return false }
            var again = composition
            _ = again.handle(double.key)
            _ = again.handle(double.key)
            return again.shown == double.shown
        }

        /// ⌫ deletes the last word-ending character, else the last character of both the
        /// screen and the composition (D32).
        mutating func backspace() {
            if endings > 0 {
                endings -= 1
            } else if !shown.isEmpty {
                shown.removeLast()
                composition.backspace()
            }
        }
    }
    private(set) var restoredDouble: RestoredDouble?
    /// The released `restoredDouble` the current key may apply to.
    private var keyRestoredDouble: RestoredDouble?

    /// D20 "Gõ lại chữ vừa xoá": a word that a word end left as typed (D4), followed through
    /// each ⌫ into it; forgotten at any key but ⌫ and at a reset.
    struct RestoredWord: Equatable {
        /// What of that word is still before the caret.
        var shown: [Unicode.Scalar]
        /// The letters ⌫ deleted from the end of the restored word, in order.
        var deleted: [Unicode.Scalar] = []
        /// Word-ending characters still before the caret.
        var endings = 1

        mutating func backspace() {
            if endings > 0 {
                endings -= 1
            } else if let last = shown.popLast() {
                deleted.insert(last, at: 0)
            }
        }

        /// `key` types the first letter ⌫ deleted again, right after the word left on screen.
        func isRetyped(by key: Unicode.Scalar) -> Bool {
            endings == 0 && !shown.isEmpty && deleted.first == key
        }
    }
    private(set) var restoredWord: RestoredWord?
    /// The `restoredWord` whose deleted letter the current key types again.
    private var keyRestoredWord: RestoredWord?

    /// D20 "Gõ lại chữ vừa xoá" past the first key after the ⌫ run, when that key went on the
    /// remembered composition (`RestoredDouble`) or on the word's keys again (`RestoredWord`):
    /// the restored word, the letters ⌫ deleted from it, how many of them the screen holds
    /// typed again (1 after that key, 0 after a ⌫ that took the key back), the word on screen
    /// and the remembered composition as that key found it, if it went on it. Lives for one key.
    struct FirstRetypedKey {
        var word: [Unicode.Scalar]
        var deleted: [Unicode.Scalar]
        var typed: Int
        var composed: [Unicode.Scalar]
        var double: RestoredDouble?

        /// `key` types the next deleted letter again.
        func isRetyped(by key: Unicode.Scalar) -> Bool {
            typed < deleted.count && deleted[typed] == key
        }
    }
    private(set) var firstRetypedKey: FirstRetypedKey?
    /// The `firstRetypedKey` whose next deleted letter the current key types again.
    private var keyFirstRetypedKey: FirstRetypedKey?
    /// The word as the app shows it while the engine lets every key in unchanged (D33, D20
    /// exception (b)); nil when not known.
    private var passThroughWord: [Unicode.Scalar]?
    static let passThroughWordLimit = 64

    /// UTF-16 units read before the caret: the longest word the engine tracks (D33) is at
    /// most 13 scalars decomposed, and one more shows whether the word goes on past the read.
    static let readLength = 16

    /// A key less than this after the previous key or click came in a burst. In a burst the
    /// D11 re-sync needs an answer that shows every key typed since the previous one
    /// (`showsKeysTypedSinceAnswer`); the D20 read and the late-answer proof need no pause.
    static let settleInterval: TimeInterval = 0.05

    /// Positions of the last replacement attempt of a key (Debug diagnostics).
    public struct Attempt: Equatable {
        public internal(set) var deleteCount: Int
        public internal(set) var selection: NSRange
        public internal(set) var predictedCaret: Int?
        public internal(set) var followedCaret: Int?
        /// The positions are those of held text (`CursorTracker.Coordinates.heldText`).
        public internal(set) var inHeldText = false
        public internal(set) var insertedLength: Int
        /// The `replacementRange` sent, or nil when nothing was sent.
        public internal(set) var replacement: NSRange?
        /// The late-answer proof, numbers only (D8): units read before the answer, sizes of
        /// the tracker's typed text and edits, edits in burst, length `rebuild` gave, and
        /// whether the text read ends with the engine's word (1/0). -1: not reached.
        public internal(set) var proofRead = -1
        public internal(set) var proofTail = -1
        public internal(set) var proofEdits = -1
        public internal(set) var proofBurst = -1
        public internal(set) var proofRebuilt = -1
        public internal(set) var proofWordAtAnswer = -1
        /// The tracker's edit history when the answer was judged: edits kept, whether older
        /// ones were dropped (`FollowedText.editLimit`), lowest location they touch. -1 or nil:
        /// not recorded.
        public internal(set) var keptEdits = -1
        public internal(set) var droppedEdits: Bool?
        public internal(set) var oldestEditLocation: Int?
        /// What `prove` found (`CursorTracker.LateProof`); nil when it did not run.
        var proofRejected: CursorTracker.LateProof.Rejection?
        var proofReplayed: Int?
        var proofForm: CursorTracker.LateProof.Form?
        /// The last unit read is the last unit this composer typed before the followed caret
        /// (1/0); -1: no read, or nothing typed to compare with.
        public internal(set) var readTailIsLast = -1

        #if DEBUG
            mutating func noteHistory(_ followed: CursorTracker.FollowedText) {
                keptEdits = followed.edits.count
                droppedEdits = followed.droppedEdits
                oldestEditLocation = followed.edits.lazy.map(\.location).min()
            }

            mutating func noteProof(_ proof: CursorTracker.LateProof) {
                proofRejected = proof.rejected
                proofReplayed = proof.edits
                proofForm = proof.form
            }

            mutating func noteReadTail(_ read: [UInt16], typed: [UInt16]) {
                guard let last = read.last, let typedLast = typed.last else { return }
                readTailIsLast = last == typedLast ? 1 : 0
            }
        #endif
    }

    public struct Outcome: Equatable {
        /// Whether `handle` returns true (key consumed).
        public internal(set) var consumed = false
        public internal(set) var kind = PerfLog.Kind.pass
        public internal(set) var attempt: Attempt?
        /// Set when this key waited for the ⌫ before it (Debug perf log, tests).
        public internal(set) var backspaceWait: BackspaceWait?
        public internal(set) var held = HeldCheck()
        /// The app answered with the range of a replacement it was still applying
        /// (`CursorTracker.caretBeforeReplacing`; Debug perf log, tests).
        public internal(set) var answeredMidReplacement = false
        /// The probe after this key's replacement (`FieldReplacement`); nil: no probe.
        var fieldProbe: FieldReplacement.Evidence?
        /// The field's classification after this key.
        var fieldClassification = FieldReplacement.Classification.unclassified
        /// Return or Tab left a word unrestored in a field that selects then types (D4).
        public internal(set) var restoreSkipped = false

        /// Perf log fields, each with a leading space (fixed words only, D8).
        public var fieldLogFields: String {
            Self.fieldLogFields(
                probe: fieldProbe, classification: fieldClassification,
                restoreSkipped: restoreSkipped)
        }

        static func fieldLogFields(
            probe: FieldReplacement.Evidence?, classification: FieldReplacement.Classification,
            restoreSkipped: Bool
        ) -> String {
            let field =
                classification == .unclassified
                ? FieldReplacement.Classification.unknown : classification
            return " probe=\(probe?.rawValue ?? "-") field=\(field.rawValue)"
                + (restoreSkipped ? " restore_skipped=1" : "")
        }
        #if DEBUG
            /// Set when this key made a D20 read (Debug perf log).
            public internal(set) var typedWordRead: TypedWordRead?
            /// How that read's answer was checked against the followed caret (`answerForRead`).
            public internal(set) var typedWordReadProof: TypedWordReadProof?
            /// While a word seeded by a D20 read is being typed: whether the word shown differs
            /// from what an engine that never read the text would show. nil: no seeded word, or
            /// the key ended it.
            public internal(set) var seedDiffers: Bool?
        #endif
    }

    #if DEBUG
        /// What a D20 read did (Debug perf log only).
        public struct TypedWordRead: Equatable {
            /// What triggered the read (D20, "Chữ cái gõ sát chữ có sẵn" for a letter).
            public enum Trigger: String { case mark, letter }
            public internal(set) var trigger: Trigger
            /// The engine was seeded with the word read and kept it.
            public internal(set) var seeded: Bool
        }

        /// The numbers of the late-answer proof at a D20 read (D8: numbers only).
        public struct TypedWordReadProof: Equatable {
            /// The app's answer to `selectedRange`.
            var selection = NSRange(location: NSNotFound, length: 0)
            var followedCaret: Int?
            var editsSinceOnTimeAnswer: Int?
            var editsInBurst = 0
            var keyInBurst = false
            /// The key came right after a ⌫ whose deleted text the tracker holds (`armBackspaceWait`).
            var afterBackspace = false
            /// nil: the proof did not run.
            var proof: CursorTracker.LateProof?
            /// Not proved, behind the followed caret, in a burst (`ReadAnswer.staleInBurst`).
            var staleInBurst = false
            /// UTF-16 units the read gave; -1: no read.
            var readUnits = -1
            /// How many of the last units read are the last units this composer typed before the
            /// followed caret; -1: no read.
            var unitsAsTyped = -1
        }
        /// The word the last `seedWord` seeded.
        private var lastSeededWord: [Unicode.Scalar] = []
        /// An engine that never read the text, fed the keys of the seeded word:
        /// `Outcome.seedDiffers` compares the real engine with `shadowPrefix` + its word.
        private var shadow: VietEngine?
        private var shadowPrefix: [Unicode.Scalar] = []
        private var pendingShadow: VietEngine?
    #endif

    // MARK: - Session events

    /// Forget the word without restoring it (D4) and what precedes the caret.
    public mutating func reset(engine: inout VietEngine) {
        engine.reset()
        tracker.invalidate()
        typedSinceAnswer = []
        before = .unknown
        checkedLockedWord = false
        produced = nil
        restoredDouble = nil
        restoredWord = nil
        firstRetypedKey = nil
        passThroughWord = nil
        undidMarkLetters = nil
        caretBeforeLastDeletion = nil
        overtypeNotApplied = nil
        moveNotApplied = nil
        commitPending = false
    }

    /// A click (or any non-key event that moves the caret) at `time`.
    public mutating func noteEvent(at time: TimeInterval?) {
        if let time { lastEventTime = time }
        caretBeforeLastDeletion = nil  // the click came between the ⌫ and the next key
        restoredDouble = nil
        restoredWord = nil
        firstRetypedKey = nil
        overtypeNotApplied = nil
        moveNotApplied = nil
        shortcutSinceAnswer = false
        typedSinceAnswer = []
    }

    /// New activation (or another client): the client may give text again.
    public mutating func activate() {
        failedReads = 0
        lastEventTime = nil
        produced = nil
        restoredDouble = nil
        restoredWord = nil
        firstRetypedKey = nil
        caretBeforeLastDeletion = nil
        overtypeNotApplied = nil
        moveNotApplied = nil
        shortcutSinceAnswer = false
        typedSinceAnswer = []
        answersStillWhileWaiting = false
        field = FieldReplacement()
        probedEarly = false
    }

    // MARK: - Commit asked by the app (D4 "Khi app đòi chốt từ")

    /// How long a commit request waits before the word ends. The same request comes when
    /// focus or the input source changes, and there `deactivateServer` follows within this
    /// time and resets the word. About twice the longest gap measured (Compatibility.md 5.13).
    public static let commitSettle: TimeInterval = 0.03

    /// What `endWordOnCommit` did.
    public enum CommitEnd: Equatable {
        /// No commit request was waiting: a key, click or reset ended the word first.
        case none
        /// The caret was right after the word: the word was restored.
        case restored
        /// Only whitespace the app typed stood between the word and the caret: the word and
        /// that whitespace were replaced by the restored word and the same whitespace.
        case restoredBeforeWhitespace
        /// The word ended without a restore.
        case reset
    }

    /// The app asked to end the word (`commitComposition`) with no key reaching the input
    /// method. True when the word would change at a word end (D4): the caller then calls
    /// `endWordOnCommit` after `commitSettle`, and any key, click or reset before that ends
    /// the word without a restore. False: the word was reset now.
    public mutating func commitRequested(engine: inout VietEngine) -> Bool {
        guard wordChangesAtEnd(engine), tracker.coordinates == .document,
            field.classification != .selectsThenTypes
        else {
            reset(engine: &engine)
            return false
        }
        commitPending = true
        return true
    }

    /// Ends the word a commit request left waiting, as at a word boundary when the caret is
    /// still right after the word or only whitespace follows it, else without a restore.
    /// One `selectedRange`, at most one read and one `insertText` (N3).
    public mutating func endWordOnCommit(engine: inout VietEngine, client: some InPlaceClient)
        -> CommitEnd
    {
        guard commitPending else { return .none }
        defer { reset(engine: &engine) }
        let shown = engine.shown
        guard case .replace(let deleteCount, let insert) = engine.endWord(),
            let caret = tracker.predictedCaret ?? tracker.followed.caret,
            caret >= shown.count, shown.count >= deleteCount
        else { return .reset }
        let answer = currentAnswer(of: client)
        let range = NSRange(location: caret - deleteCount, length: deleteCount)
        if answer == NSRange(location: caret, length: 0) {
            client.insertText(insert.description, replacementRange: range)
            return .restored
        }
        guard
            let whitespace = whitespaceTyped(
                after: shown, endingAt: caret, answer: answer, client: client)
        else {
            return .reset
        }
        client.insertText(
            insert.description + whitespace,
            replacementRange: NSRange(
                location: range.location, length: deleteCount + whitespace.utf16.count))
        return .restoredBeforeWhitespace
    }

    /// A word end would replace letters of the engine's word (D4).
    private func wordChangesAtEnd(_ engine: VietEngine) -> Bool {
        guard engine.isComposing, engine.lastShown != nil else { return false }
        var ending = engine
        if case .replace(let deleteCount, _) = ending.endWord() { return deleteCount > 0 }
        return false
    }

    /// The whitespace between `word`, ending at `caret`, and the app's `answer` after it, read
    /// once with the word: the app ran the key it kept (Tab) after asking for the commit.
    /// nil when the answer is not a caret past `caret`, or the text read is not `word` then
    /// spaces, tabs or line breaks.
    private mutating func whitespaceTyped(
        after word: [Unicode.Scalar], endingAt caret: Int, answer: NSRange,
        client: some InPlaceClient
    ) -> String? {
        guard !readUnavailable, answer.length == 0, answer.location != NSNotFound,
            answer.location > caret,
            answer.location - caret <= Self.readLength
        else { return nil }
        let start = caret - word.count
        let length = answer.location - start
        guard let read = client.text(in: NSRange(location: start, length: length)) else {
            readFailed()
            return nil
        }
        readGaveText()
        let units = Array(read.utf16)
        guard units.count == length else { return nil }
        let gap = units[word.count...]
        guard gap.allSatisfy(Self.isTypedWhitespace),
            String(decoding: units[..<word.count], as: UTF16.self)
                .precomposedStringWithCanonicalMapping
                == String(String.UnicodeScalarView(word))
        else { return nil }
        return String(decoding: gap, as: UTF16.self)
    }

    /// Space, tab and line breaks: what Tab or Return types, auto-indent included.
    static func isTypedWhitespace(_ unit: UInt16) -> Bool {
        unit == 0x20 || unit == 0x09 || unit == 0x0A || unit == 0x0D
    }

    // MARK: - Keys

    /// ⌘ went up with no key reaching the input method (`UnseenShortcut`): the app may have
    /// run a menu key equivalent (⌘A in TextEdit). One `selectedRange` (D11 "Sau phím tắt")
    /// tells. A caret with no selection keeps the word (⌘ pressed alone, a system shortcut)
    /// when it is the caret this composer follows, or when it follows none; any other answer
    /// is handled as a shortcut key.
    public mutating func unseenShortcut(
        time: TimeInterval?, engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome {
        if commitPending { reset(engine: &engine) }
        let answer = Self.selectedRange(of: client)
        let followed = tracker.predictedCaret ?? tracker.followed.caret
        if answer.location != NSNotFound, answer.length == 0,
            followed == nil || followed == answer.location
        {
            return Outcome(kind: .shortcutKept)
        }
        return handle(.ignore, time: time, engine: &engine, client: client)
    }

    /// Types the characters held after a ⌘ shortcut the app had not run yet (`ModifierCopies`) in
    /// one insertion at the caret, which the app places after the shortcut's command (D11 "Bản sao
    /// phím bổ trợ"). They start a new word without the D20 read, as the app still answers with its
    /// state before the shortcut. The caret stays unfollowed, as after the shortcut.
    public mutating func typeHeld(
        _ keys: [Unicode.Scalar], engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome {
        if commitPending { reset(engine: &engine) }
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
        typedSinceAnswer += typed.utf16
        client.insertText(
            typed, replacementRange: NSRange(location: NSNotFound, length: NSNotFound))
        return Outcome(consumed: true, kind: .heldTyped)
    }

    /// One key in in-place mode. `time` is the event's timestamp (nil if unknown).
    public mutating func handle(
        _ route: KeyRoute, time: TimeInterval?, engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome {
        if commitPending { reset(engine: &engine) }
        #if DEBUG
            // Feed the key to the unseeded shadow before the real engine changes.
            if shadow != nil {
                if case .character(let c) = route, engine.isComposing {
                    _ = shadow?.handle(c)
                } else {
                    shadow = nil
                }
            }
            var outcome = handleTracked(route, time: time, engine: &engine, client: client)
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
            outcome.backspaceWait = keyWait
            outcome.held = heldAfterKey
            outcome.answeredMidReplacement = answeredMidReplacement
            outcome.fieldProbe = keyProbe
            outcome.fieldClassification = field.classification
            return outcome
        #else
            var outcome = handleTracked(route, time: time, engine: &engine, client: client)
            outcome.backspaceWait = keyWait
            outcome.held = heldAfterKey
            outcome.answeredMidReplacement = answeredMidReplacement
            outcome.fieldProbe = keyProbe
            outcome.fieldClassification = field.classification
            return outcome
        #endif
    }

    private var heldAfterKey: HeldCheck {
        var check = keyHeld
        check.inHeldText = tracker.coordinates == .heldText
        check.length = check.inHeldText ? tracker.followed.caret : nil
        return check
    }

    /// `handleKey`, then whether the key undid a mark by a double key (`undidMarkLetters`).
    private mutating func handleTracked(
        _ route: KeyRoute, time: TimeInterval?, engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome {
        keySeededWord = nil
        var shownBefore: [Unicode.Scalar]?
        if case .character = route, engine.lastShown != nil { shownBefore = engine.shown }
        if case .character = route, !engine.isComposing { undidMarkLetters = nil }  // a new word
        let outcome = handleKey(route, time: time, engine: &engine, client: client)
        if case .character(let key) = route, engine.lastShown != nil,
            let prior = shownBefore ?? keySeededWord,
            Self.undidMark(before: prior, after: engine.shown, key: key)
        {
            undidMarkLetters = engine.shown.count
        }
        if case .backspace = route, let letters = undidMarkLetters, engine.shown.count < letters {
            undidMarkLetters = nil
        }
        return outcome
    }

    private mutating func handleKey(
        _ route: KeyRoute, time: TimeInterval?, engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome {
        let settled = isSettled(at: time)
        let sinceLast: TimeInterval? = time.flatMap { t in lastEventTime.map { t - $0 } }
        if let time { lastEventTime = time }
        lateRead = nil
        readProvedLate = false
        keyHeld = HeldCheck()
        answeredMidReplacement = false
        keyAnswer = nil
        keyProbe = nil
        keyTypedSinceAnswer = typedSinceAnswer
        keyKeysAtCaret = keysAtCaret
        keysAtCaret = []
        keyWordAfterUnseenEnd = nil
        lockedCheckSelection = nil
        tracker.lateness.keyInBurst = !settled
        armBackspaceWait(sinceLast: sinceLast)
        let lastProduced = takeProducedWord(for: route)
        let lastRestoredDouble = restoredDouble
        restoredDouble = nil
        keyRestoredDouble = nil
        if case .character = route, let lastRestoredDouble, lastRestoredDouble.released {
            keyRestoredDouble = lastRestoredDouble
        }
        let lastRestoredWord = restoredWord
        restoredWord = nil
        keyRestoredWord = nil
        if case .character(let scalar) = route, let lastRestoredWord,
            lastRestoredWord.isRetyped(by: scalar)
        {
            keyRestoredWord = lastRestoredWord
        }
        let lastRetype = firstRetypedKey
        firstRetypedKey = nil
        keyFirstRetypedKey = nil
        if case .character(let scalar) = route, let lastRetype,
            lastRetype.typed == 0 || lastRetype.isRetyped(by: scalar)
        {
            keyFirstRetypedKey = lastRetype
        }

        switch route {
        case .ignore:
            // D4: shortcuts, Esc only reset; nothing is restored.
            reset(engine: &engine)
            shortcutSinceAnswer = true
            return Outcome(kind: .reset)
        case .move, .step:
            // D4, as `ignore`. The app may apply the key, and those before it in the run,
            // after this composer's next call.
            let caret = tracker.followed.caret
            reset(engine: &engine)
            moveNotApplied = KeyNotApplied.run(keyMoveRun, then: route, caret: caret)
            return Outcome(kind: .reset)
        case .backspace:
            if !engine.isComposing, var remembered = lastRestoredDouble {
                remembered.backspace()
                if !remembered.shown.isEmpty, remembered.composition.isComposing {
                    restoredDouble = remembered
                }
            }
            if !engine.isComposing, var restored = lastRestoredWord {
                restored.backspace()
                if !restored.shown.isEmpty { restoredWord = restored }
            }
            let composedBefore = engine.isComposing ? engine.shown : nil
            if engine.isComposing, engine.lastShown == nil, var word = passThroughWord,
                !word.isEmpty
            {
                word.removeLast()
                passThroughWord = word
            } else {
                passThroughWord = nil
            }
            let outcome = handleBackspace(lastProduced: lastProduced, engine: &engine)
            // ⌫ right after the first retyped key: the typist took it back.
            // D32 deletes a word of one character whole; the key went on it all the same.
            if var retype = lastRetype, retype.typed == 1, composedBefore == retype.composed,
                engine.isComposing || retype.composed.count == 1
            {
                let shown = engine.isComposing ? engine.shown : []
                retype.typed = 0
                retype.composed = shown
                firstRetypedKey = retype
            }
            return outcome
        case .endWord:
            if let retype = lastRetype, retype.typed == 0, showsRetyped(retype, engine: engine) {
                return endTakenBack(retype, engine: &engine, client: client)
            }
            return handleEndWord(engine: &engine, client: client)
        case .character(let scalar):
            return handleCharacter(scalar, settled: settled, engine: &engine, client: client)
        }
    }

    /// Arms the wait of N3 "Ngoại lệ sau ⌫ chưa áp" when this key came less than
    /// `backspaceWaitWindow` after a ⌫ whose deleted text the tracker still holds at the
    /// followed caret, after a key over a selection ("Ngoại lệ gõ đè vùng chọn"), or after a
    /// key that moved the caret from the followed one ("Ngoại lệ sau phím di chuyển chưa áp"). The
    /// key's first `selectedRange` disarms it.
    private mutating func armBackspaceWait(sinceLast: TimeInterval?) {
        keyWait = nil
        armedBackspaceWait = nil
        if let pending = caretBeforeLastDeletion, let sinceLast, sinceLast >= 0,
            sinceLast < Self.backspaceWaitWindow,
            let caret = tracker.followed.caret, tracker.caretBeforeDeletion == pending
        {
            armedBackspaceWait = KeyNotApplied(
                pending: NSRange(location: pending, length: 0),
                applied: NSRange(location: caret, length: 0))
        }
        if let overtype = overtypeNotApplied, let sinceLast, sinceLast >= 0,
            sinceLast < Self.backspaceWaitWindow
        {
            armedBackspaceWait = overtype
        }
        if let move = moveNotApplied, let sinceLast, sinceLast >= 0,
            sinceLast < Self.backspaceWaitWindow
        {
            armedBackspaceWait = move
        }
        if answersStillWhileWaiting { armedBackspaceWait = nil }
        caretBeforeLastDeletion = nil
        overtypeNotApplied = nil
        keyMoveRun = moveNotApplied
        moveNotApplied = nil
    }

    /// Hands the produced word to this key, its last one; a character right after the one ⌫
    /// over the word-ending character may compare with it (`keyProduced`). Returns the word
    /// as it was before this key.
    private mutating func takeProducedWord(for route: KeyRoute) -> ProducedWord? {
        let lastProduced = produced
        produced = nil
        keyProduced = nil
        if case .character = route, let lastProduced, lastProduced.backspaced {
            keyProduced = lastProduced.word
        }
        return lastProduced
    }

    /// ⌫ is never consumed and makes no client call (D32, N3): the app's own Delete removes
    /// the last character shown, marks included, and the engine drops the same letter.
    private mutating func handleBackspace(lastProduced: ProducedWord?, engine: inout VietEngine)
        -> Outcome
    {
        let wasComposing = engine.isComposing
        let recordedBefore = tracker.followed.editsRecorded
        typedSinceAnswer = []
        engine.backspace()
        if wasComposing {
            tracker.backspacePassedThrough()
        } else {
            tracker.backspaceOutsideWord()
        }
        if !engine.isComposing {
            tracker.endWord()
            before = .unknown
            checkedLockedWord = false
        }
        if !wasComposing, let lastProduced, !lastProduced.backspaced {
            // The one ⌫ over the character that ended the produced word.
            produced = ProducedWord(word: lastProduced.word, backspaced: true)
        }
        if tracker.followed.editsRecorded != recordedBefore,
            let pending = tracker.caretBeforeDeletion
        {
            caretBeforeLastDeletion = pending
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
            let passThroughWord,
            !passThroughWord.isEmpty
        {
            restored = RestoredWord(shown: passThroughWord)
        }
        let end = engine.endWord()
        if case .passThrough = end, ending.lastShown != nil, let wordBefore {
            restored = Self.restoredWord(ending, word: wordBefore, deleteCount: 0, insert: [])
        }
        if case .replace(let deleteCount, let insert) = end {
            if field.classification == .selectsThenTypes {
                result.restoreSkipped = true
            } else {
                result = replace(
                    deleteCount: deleteCount, insert: insert, selection: nil, client: client,
                    word: wordBefore)
                if result.kind != .mismatch, result.kind != .unsupported, let wordBefore {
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
        restoredDouble = remembered
        restoredWord = restored
        result.consumed = false
        return result
    }

    private mutating func handleCharacter(
        _ scalar: Unicode.Scalar, settled: Bool, engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome {
        if let retype = keyFirstRetypedKey, showsRetyped(retype, engine: engine) {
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
        // D20 reads at any pace, keys in a burst included (D20, "Phạm vi").
        if !engine.isComposing, addMarksEnabled, before == .unknown, !readUnavailable {
            if Self.isMarkKey(scalar, method: engine.options.inputMethod) {
                return addMarks(scalar, letter: false, engine: &engine, client: client)
            }
            if Self.isLetter(scalar) {
                return addMarks(scalar, letter: true, engine: &engine, client: client)
            }
        }
        if engine.isSpellingLocked, !checkedLockedWord, !readUnavailable,
            settled || wordGoesOnPastKeysTypedSinceAnswer(engine),
            Self.isMarkKey(scalar, method: engine.options.inputMethod),
            let outcome = checkLockedWord(scalar, settled: settled, engine: &engine, client: client)
        {
            return outcome
        }
        return character(scalar, selection: nil, settled: settled, engine: &engine, client: client)
    }

    private func isSettled(at time: TimeInterval?) -> Bool {
        guard let time, let last = lastEventTime else { return true }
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
    private mutating func character(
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
        let passThroughBefore = tracked ? nil : passThroughWord
        passThroughWord = nil
        let engineAtKey = engine
        let action = engine.handle(scalar)
        switch action {
        case .passThrough:
            if let selection, Self.isOvertyped(selection) {
                result = passOverSelection(scalar, selection: selection)
            } else if let probed = probeFieldEarly(
                adding: TextBuffer([scalar]), word: wordBefore, engine: engine,
                client: client)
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
            result =
                probeFieldEarly(adding: insert, word: wordBefore, engine: engine, client: client)
                ?? replace(deleteCount: 0, insert: insert, selection: nil, client: client)
        case .replace(let deleteCount, let insert):
            result = replace(
                deleteCount: deleteCount, insert: insert, selection: selection, client: client,
                word: wordBefore, keyOnWord: tracked ? (engineAtKey, scalar) : nil)
            if let unseenEnd = keyWordAfterUnseenEnd {
                beginWordAfterUnseenEnd(unseenEnd, key: scalar, result: result, engine: &engine)
                return result
            }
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
        if engine.isComposing, engine.lastShown == nil {
            passThroughWord = Self.passThroughWord(
                after: scalar, action: action, word: tracked ? wordBefore : nil,
                before: passThroughBefore)
        }
        if !engine.isComposing {
            if !tracked, VietEngine.endsWord(scalar), engine.options.autoRestore,
                let passThroughBefore,
                !passThroughBefore.isEmpty
            {
                restoredWord = RestoredWord(shown: passThroughBefore)
            }
            noteWordEnded(
                by: scalar, action: action, result: result, word: wordBefore, tracked: tracked,
                engineBefore: engineBefore)
            if result.kind != .mismatch, result.kind != .unsupported, let ending, let wordBefore {
                switch action {
                case .replace(let deleteCount, let insert):
                    restoredDouble = Self.restoredDouble(
                        ending, word: wordBefore, deleteCount: deleteCount,
                        insert: Array(insert.dropLast()))
                    restoredWord = Self.restoredWord(
                        ending, word: wordBefore, deleteCount: deleteCount,
                        insert: Array(insert.dropLast()))
                case .passThrough:
                    restoredWord = Self.restoredWord(
                        ending, word: wordBefore, deleteCount: 0, insert: [])
                }
            }
        }
        return result
    }

    /// D11 "Dựng lại khi lệch": the text changed behind the engine's back. Seeds the engine
    /// with the word really before the caret, reusing the read `replace` made at the same
    /// answer (N3), and applies the key to it. nil: nothing to re-sync with; the engine is
    /// reset.
    private mutating func resync(
        _ scalar: Unicode.Scalar, at seen: NSRange, attempt: Attempt?,
        engine: inout VietEngine, client: some InPlaceClient
    ) -> Outcome? {
        let earlier = lateRead?.location == seen.location ? lateRead : nil
        reset(engine: &engine)
        // A read that gave nothing usable is not made again for this key.
        if earlier == nil || earlier?.text != nil,
            var resynced = Self.asResync(
                seedWord(
                    scalar, selection: seen, engine: &engine, client: client,
                    alreadyRead: earlier?.text))
        {
            resynced.attempt = attempt
            return resynced
        }
        engine.reset()
        return nil
    }

    /// `showsKeysTypedSinceAnswer` on the text before `seen`, read once per key (N3): `replace`
    /// may have read it, and `resync` reuses it.
    private mutating func answerShowsKeysTypedSinceAnswer(
        _ seen: NSRange, client: some InPlaceClient
    ) -> Bool {
        guard keysTypedSinceAnswer != nil, seen.length == 0, seen.location != NSNotFound,
            seen.location > 0
        else {
            return false
        }
        if lateRead?.location != seen.location {
            lateRead = (seen.location, readBefore(seen.location, client: client))
        }
        return lateRead?.text.map(showsKeysTypedSinceAnswer) ?? false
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
    private func wordGoesOnPastKeysTypedSinceAnswer(_ engine: VietEngine) -> Bool {
        guard let typed = keysTypedSinceAnswer else { return false }
        let word = engine.shown
        return word.count > typed.count && word.suffix(typed.count).elementsEqual(typed)
    }

    /// `keyTypedSinceAnswer` as precomposed scalars; nil under two units, since Chromium's cache
    /// answers an older text followed by the unit inserted at the caret last (`CursorTracker.prove`,
    /// form (b)).
    private var keysTypedSinceAnswer: [Unicode.Scalar]? {
        let typed = String(decoding: keyTypedSinceAnswer, as: UTF16.self)
            .precomposedStringWithCanonicalMapping
        return keyTypedSinceAnswer.count >= 2 ? Array(typed.unicodeScalars) : nil
    }

    /// A seeded outcome relabelled as a D11 re-sync; nil when nothing was seeded.
    private static func asResync(_ seeded: Outcome?) -> Outcome? {
        guard var outcome = seeded, outcome.kind == .seed || outcome.kind == .seedPass else {
            return nil
        }
        outcome.kind = outcome.kind == .seed ? .resync : .resyncPass
        return outcome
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
        typedSinceAnswer = []
        let typed = String(Character(scalar))
        tracker.anchor(at: selection.location)
        tracker.typedAtCaret(typed)
        overtypeNotApplied = KeyNotApplied(
            pending: selection,
            applied: NSRange(location: selection.location + typed.utf16.count, length: 0))
        return Outcome(consumed: false, kind: .overtype)
    }

    /// D11: the app's text is not what the engine thinks and nothing was sent for this key,
    /// so the key starts over alone; whether it is consumed. The caret is forgotten, so the
    /// tracker records nothing.
    private mutating func typeAlone(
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
    private mutating func noteWordEnded(
        by scalar: Unicode.Scalar, action: Action, result: Outcome,
        word wordBefore: [Unicode.Scalar]?, tracked: Bool,
        engineBefore: VietEngine?
    ) {
        let failed = result.kind == .mismatch || result.kind == .unsupported
        if failed { tracker.invalidate() } else { tracker.endWord() }
        before = failed ? .unknown : .noWord
        checkedLockedWord = false
        if !failed, tracked, undidMarkLetters == nil, let wordBefore,
            let word = Self.producedWord(
                wordBefore, ending: scalar, action: action, engineBefore: engineBefore)
        {
            produced = ProducedWord(word: word)
        }
        undidMarkLetters = nil
    }

    // MARK: - D4 "Ranh giới từ không tới bộ gõ"

    /// The key put `typed` at the caret without a range and its word goes on: an unseen word
    /// end may follow it (`UnseenWordEnd`).
    private mutating func noteKeyAtCaret(
        _ scalar: Unicode.Scalar, typed: String, engineAtKey: VietEngine,
        engine: VietEngine
    ) {
        guard engine.isComposing else { return }
        var keys = keyKeysAtCaret
        keyKeysAtCaret = []  // not read past this point of the key; keeps the buffer unique
        if keys.count >= UnseenWordEnd.keyLimit {
            keys.removeFirst(keys.count - UnseenWordEnd.keyLimit + 1)
        }
        keys.append(
            UnseenWordEnd.KeyAtCaret(
                engineBefore: engineAtKey, key: scalar, typed: Array(typed.utf16)))
        keysAtCaret = keys
    }

    /// The text read before `selection` shows an unseen word end in the word `keyOnWord` holds
    /// (`UnseenWordEnd.find`): the caret is anchored at the app's answer and the split is sent
    /// in one `insertText`. nil: no such word end.
    private mutating func endWordAtUnseenBoundary(
        _ keyOnWord: (engine: VietEngine, key: Unicode.Scalar),
        selection: NSRange, read: [UInt16], attempt: Attempt,
        client: some InPlaceClient
    ) -> Outcome? {
        guard tracker.coordinates == .document, selection.length == 0,
            let followed = tracker.followed.caret,
            let unseenEnd = UnseenWordEnd.find(
                read: read, caret: selection.location, followed: followed,
                word: keyOnWord.engine, key: keyOnWord.key,
                keysAtCaret: keyKeysAtCaret, typedSinceAnswer: keyTypedSinceAnswer),
            ClientRange.isUsable(position: selection.location)
        else { return nil }
        tracker.anchor(at: selection.location)
        keyWordAfterUnseenEnd = unseenEnd
        var attempt = attempt
        attempt.followedCaret = selection.location
        return replaceAtFollowed(
            selection.location, deleteCount: unseenEnd.range.length, text: unseenEnd.text,
            kind: .unseenWordEnd, attempt: attempt, client: client)
    }

    /// The engine goes on with the word after an unseen word end, the key applied; the word
    /// state that belonged to the word before it is dropped.
    private mutating func beginWordAfterUnseenEnd(
        _ unseenEnd: UnseenWordEnd, key: Unicode.Scalar, result: Outcome,
        engine: inout VietEngine
    ) {
        engine = unseenEnd.engine
        checkedLockedWord = false
        passThroughWord = nil
        restoredDouble = nil
        restoredWord = nil
        produced = nil
        if !engine.isComposing {
            let wordBefore = unseenEnd.engineBeforeKey.shown
            noteWordEnded(
                by: key, action: unseenEnd.action, result: result, word: wordBefore,
                tracked: !wordBefore.isEmpty, engineBefore: unseenEnd.engineBeforeKey)
        }
    }

    // MARK: - D20 "Từ hệ thống vừa sửa"

    /// The word left in the app when `key`, a word-ending character, ended `word` with
    /// `action`; nil when the key is not printable or D4 restored the word. `engineBefore`:
    /// the engine before the key when consonant shortcuts (D21) are on, to tell an expansion
    /// from a restore.
    static func producedWord(
        _ word: [Unicode.Scalar], ending key: Unicode.Scalar, action: Action,
        engineBefore: VietEngine?
    ) -> [Unicode.Scalar]? {
        guard !KeyRouter.isControlOrFunctionKey(key) else { return nil }
        switch action {
        case .passThrough:
            return word
        case .replace(let deleteCount, let insert):
            guard insert.last == key, deleteCount <= word.count else { return nil }
            // A D4 restore, unless the same engine without consonant shortcuts leaves the
            // word as it is (then a D21 expansion changed it).
            guard var plain = engineBefore else { return nil }
            plain.options.advanced = .off
            guard case .passThrough = plain.endWord() else { return nil }
            return Array(word.dropLast(deleteCount)) + insert.dropLast()
        }
    }

    /// D26 seen from the text: the key removed a mark and put its own letter at the end
    /// ("cả" + r → "car"). No other key does both.
    static func undidMark(before: [Unicode.Scalar], after: [Unicode.Scalar], key: Unicode.Scalar)
        -> Bool
    {
        guard let last = after.last,
            String(Character(last)).lowercased() == String(Character(key)).lowercased()
        else { return false }
        return markCount(after) < markCount(before)
    }

    /// Marks in `word`: combining marks once decomposed, and the stroke of đ.
    static func markCount(_ word: [Unicode.Scalar]) -> Int {
        var count = 0
        for scalar in word {
            if scalar == "đ" || scalar == "Đ" {
                count += 1
                continue
            }
            for part in String(Character(scalar)).decomposedStringWithCanonicalMapping
                .unicodeScalars
            where part.properties.generalCategory == .nonspacingMark {
                count += 1
            }
        }
        return count
    }

    /// `shown`, the word read before the caret, is what `key` makes of `own` (the word this
    /// composer produced), ignoring case, and is not `own` itself: the system already changed
    /// the word the way this key would. Engine only, no client call.
    static func isSystemFix(
        _ shown: [Unicode.Scalar], of own: [Unicode.Scalar], key: Unicode.Scalar,
        options: EngineOptions
    ) -> Bool {
        let read = string(shown).precomposedStringWithCanonicalMapping
        let mine = string(own)
        guard read != mine else { return false }
        var probe = VietEngine(options: options)
        guard probe.seed(displayed: own), case .replace = probe.handle(key) else { return false }
        return string(probe.shown).lowercased() == read.lowercased()
    }

    private static func string(_ scalars: [Unicode.Scalar]) -> String {
        var view = String.UnicodeScalarView()
        view.append(contentsOf: scalars)
        return String(view)
    }

    // MARK: - D11 "Từ đã hết hợp lệ"

    /// On the first mark key of a word past valid (D30), reads the word before the caret once:
    /// if it is not the engine's word, starts over from the real text and applies the key.
    /// Such a word's keys ask nothing, so a text the app replaced without telling the input
    /// method (⌘A in Chrome's address bar) would otherwise go unnoticed. nil: handle the key
    /// as usual.
    private mutating func checkLockedWord(
        _ scalar: Unicode.Scalar, settled: Bool, engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome? {
        checkedLockedWord = true
        let selection = askSelection(client: client)
        lockedCheckSelection = selection
        // A selection here is the app's (an autocomplete, text selected with a shortcut the
        // input method never saw): the word before it counts, the key replaces it either way.
        guard selection.location != NSNotFound, selection.length != NSNotFound,
            selection.location >= 0, selection.length >= 0
        else { return nil }
        let read: String?
        if selection.location == 0 {
            read = nil
        } else {
            let text = readBefore(selection.location, client: client)
            lateRead = (selection.location, text)
            guard let text else { return nil }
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
        if let read,
            tracker.rebuild(
                Array(read.utf16), at: selection, accept: { Self.word(in: $0) == shown }) != nil
        {
            return nil
        }
        if let read,
            let outcome = endWordAtUnseenBoundary(
                (engine, scalar), selection: selection, read: Array(read.utf16),
                attempt: Attempt(
                    deleteCount: 0, selection: selection, predictedCaret: tracker.predictedCaret,
                    followedCaret: tracker.followed.caret, insertedLength: 0),
                client: client), let unseenEnd = keyWordAfterUnseenEnd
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

    // MARK: - D20 "Thêm dấu cho từ đã gõ"

    /// The answer a D20 read starts from, after the late-answer proof (`answerForRead`).
    private struct ReadAnswer {
        var selection: NSRange
        /// The text before `selection`, when read.
        var read: String?
        var didRead = false
        /// Behind the followed caret, not proved late, and in a burst: neither anchored at
        /// nor seeded from.
        var staleInBurst = false
        #if DEBUG
            var check = TypedWordReadProof()
        #endif

        /// A read that gave nothing usable is not made again for this key (N3).
        var allowsSeed: Bool { !(didRead && read == nil || staleInBurst) }
    }

    /// D20: seeds the engine with the word right before the caret, as displayed, and applies
    /// the key to it in place or at the caret. Any odd answer from the client means no seed
    /// (D18).
    ///
    /// `letter`: a plain letter, not a mark key. Whether it joins the word is decided before
    /// anything is sent (`seedWord`), so a letter that does not join makes the same calls as
    /// an unseeded key after the read.
    private mutating func addMarks(
        _ scalar: Unicode.Scalar, letter: Bool = false, engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome {
        #if DEBUG
            prepareShadow(for: scalar, engine: engine)
            let afterBackspace = armedBackspaceWait != nil
        #endif
        let answer = answerForRead(askSelection(client: client), client: client)
        let afterShortcut = shortcutSinceAnswer
        shortcutSinceAnswer = false
        let selection = answer.selection
        if !answer.staleInBurst, selection.length == 0, selection.location != NSNotFound,
            selection.location >= 0
        {
            tracker.anchor(at: selection.location, afterShortcut: afterShortcut)
            if let read = answer.read {
                tracker.learnHeldText(Array(read.utf16), at: selection.location)
            }
        }
        var outcome =
            answer.allowsSeed
            ? seedWord(
                scalar, selection: selection, engine: &engine, client: client,
                alreadyRead: answer.read,
                rule: letter ? .letter : .mark)
            : nil
        if var failed = outcome, failed.kind == .mismatch || failed.kind == .unsupported {
            // Nothing was sent and the engine and caret were reset: the key goes in as typed.
            failed.consumed = typeCharacter(scalar, client: client)
            outcome = failed
        }
        if outcome == nil {
            // With an empty engine the key never replaces text, so it asks nothing more.
            engine.reset()
            outcome = character(scalar, selection: selection, engine: &engine, client: client)
            if outcome?.kind == .pass || outcome?.kind == .insert { outcome?.kind = .seedNone }
        }
        var traced = outcome ?? Outcome()
        #if DEBUG
            let seeded =
                traced.kind == .seed || traced.kind == .seedPass || traced.kind == .seedKept
            var check = answer.check
            check.afterBackspace = afterBackspace
            check.staleInBurst = answer.staleInBurst
            traced.typedWordRead = TypedWordRead(trigger: letter ? .letter : .mark, seeded: seeded)
            traced.typedWordReadProof = check
        #endif
        return traced
    }

    /// The answer a D20 read starts from. The app may answer from before the last ⌫: when the
    /// D20 read at its answer plus the edits it lacks ends at the followed caret, the read is
    /// that text there (D11 "App trả lời chậm"; `CursorTracker.prove`, `cacheForm`).
    private mutating func answerForRead(_ selection: NSRange, client: some InPlaceClient)
        -> ReadAnswer
    {
        var answer = ReadAnswer(selection: selection)
        #if DEBUG
            answer.check = TypedWordReadProof(
                selection: selection, followedCaret: tracker.followed.caret,
                editsSinceOnTimeAnswer: tracker.lateness.editsSinceOnTimeAnswer,
                editsInBurst: tracker.lateness.editsInBurst, keyInBurst: tracker.lateness.keyInBurst
            )
        #endif
        guard let caret = tracker.followed.caret, selection.length == 0,
            selection.location != NSNotFound,
            selection.location >= 0, !tracker.followed.edits.isEmpty
        else {
            return answer
        }
        answer.didRead = true
        answer.read = readBefore(selection.location, client: client)
        let proof = answer.read.map {
            tracker.prove(
                Array($0.utf16), at: selection, cacheForm: true, requireDeletedText: true,
                accept: { _ in true })
        }
        #if DEBUG
            answer.check.proof = proof
            if let read = answer.read.map({ Array($0.utf16) }) {
                let typed = tracker.followed.typedBeforeCaret
                answer.check.readUnits = read.count
                answer.check.unitsAsTyped =
                    zip(read.reversed(), typed.reversed()).prefix { $0 == $1 }.count
            }
        #endif
        let units = answer.read.map { Array($0.utf16) }
        if let rebuilt = proof?.text {
            let count = min(caret, Self.readLength, rebuilt.count)
            answer.read = String(decoding: rebuilt.suffix(count), as: UTF16.self)
            answer.selection = NSRange(location: caret, length: 0)
            readProvedLate = true
            if tracker.coordinates == .heldText {
                keyHeld.answer = proof?.form == .cache ? .cache : .before
                keyHeld.lacking = proof?.edits
            }
        } else if tracker.coordinates == .document, let units,
            let match = tracker.heldTextShown(units, at: selection, cacheForm: true)
        {
            // The client holds only the word before the caret: the word is the held text after
            // every edit, where the client takes the range once it has applied them.
            tracker.useHeldText()
            noteHeld(match, switched: .held)
            if let now = tracker.followed.caret, let held = tracker.followed.held {
                answer.read = String(
                    decoding: held.known.suffix(min(now, Self.readLength)), as: UTF16.self)
                answer.selection = NSRange(location: now, length: 0)
                readProvedLate = match.lacking > 0
            }
        } else if tracker.coordinates == .heldText {
            if selection.location == caret {
                keyHeld.answer = .now
            } else if let units, tracker.showsDocument(units, at: selection) {
                // Followed again from the answer, in the coordinates of the document.
                tracker.useDocumentCoordinates()
                keyHeld.switched = .doc
            } else {
                keyHeld.answer = HeldCheck.Answer.none
                // As in `replaceInHeldText`; after a pause `addMarks` anchors at the answer.
                if tracker.lateness.keyInBurst { answer.staleInBurst = true }
            }
        } else if selection.location < caret, tracker.lateness.keyInBurst {
            // Not proved, but in a burst (`LatenessBudget.editsInBurst`): the app is further
            // behind than `rebuild` replays. Anchoring here would move the followed caret back,
            // and the next word's first replacement would land in this word.
            answer.staleInBurst = true
        }
        return answer
    }

    #if DEBUG
        /// The key alone on an empty engine: what the document would get without a seed.
        private mutating func prepareShadow(for scalar: Unicode.Scalar, engine: VietEngine) {
            var plain = engine
            plain.reset()
            _ = plain.handle(scalar)
            pendingShadow = plain
            lastSeededWord = []
        }
    #endif

    /// How `seedWord` decides whether the key joins the word read.
    enum SeedRule {
        /// D11 re-sync: the key always applies to the word read.
        case resync
        /// D20, a tone or transform key typed first after a reset.
        case mark
        /// D20, a plain letter typed first after a reset ("Chữ cái gõ sát chữ có sẵn").
        case letter
    }

    /// Seeds the engine with the word before `selection` and applies the key; nil when
    /// nothing was seeded and the caller handles the key as the first of a new word.
    /// `alreadyRead`: the text of the same range, when the caller read it (one read per key,
    /// N3). `allowSelection`: a selection after the word is an app's suggestion (D11); D20
    /// itself never seeds with a selection.
    private mutating func seedWord(
        _ scalar: Unicode.Scalar, selection: NSRange, engine: inout VietEngine,
        client: some InPlaceClient, alreadyRead: String? = nil,
        allowSelection: Bool = false, rule: SeedRule = .resync
    ) -> Outcome? {
        if selection.location == NSNotFound || selection.length == NSNotFound {
            readFailed()  // no position: no read, the key starts a word
            return nil
        }
        guard selection.location >= 0, selection.length == 0 || allowSelection else { return nil }
        let location = selection.location
        if location == 0 {
            before = .noWord
            return nil
        }
        guard let text = textForSeed(before: location, alreadyRead: alreadyRead, client: client)
        else { return nil }
        tracker.learnHeldText(Array(text.utf16), at: location)
        let word = Self.trailingWord(text)
        if word.isEmpty {
            before = .noWord
            return nil
        }
        let addsMarksToTypedWord = rule != .resync
        // The word may go on before what was read: too long to be one the engine tracks.
        if word.count == text.unicodeScalars.count && location > text.utf16.count {
            return addsMarksToTypedWord
                ? continueForeignWord(
                    word, scalar, location: location, whole: false,
                    engine: &engine, client: client) : nil
        }
        if rule != .resync, let remembered = keyRestoredDouble, remembered.shown == word,
            let outcome = applyToRestoredDouble(
                remembered, scalar, selection: selection, engine: &engine,
                client: client)
        {
            return outcome
        }
        // Exception (a) wins: an upper-case key after a lower-case letter starts a new word.
        if rule != .resync, let restored = keyRestoredWord, restored.shown == word,
            !Self.startsNewWord(scalar, after: word),
            let outcome = retypeRestoredWord(
                word, scalar, selection: selection, engine: &engine, client: client)
        {
            return outcome
        }
        // Every scalar the engine accepts is in the BMP, so scalar counts are UTF-16 counts.
        guard word.allSatisfy({ $0.utf16.count == 1 }), engine.seed(displayed: word) else {
            return addsMarksToTypedWord
                ? continueForeignWord(
                    word, scalar, location: location, engine: &engine, client: client) : nil
        }
        keySeededWord = word
        // D20 "Từ hệ thống vừa sửa": keep the text; the engine goes on from the word shown.
        if rule == .mark, let own = keyProduced,
            Self.isSystemFix(word, of: own, key: scalar, options: engine.options)
        {
            noteSeeded(word, engine: engine)
            return Outcome(consumed: true, kind: .seedKept)
        }
        let lockedBefore = engine.isSpellingLocked
        let action = engine.handle(scalar)
        guard
            Self.keyJoins(
                scalar, word: word, action: action, rule: rule, lockedBefore: lockedBefore,
                validPrefix: Self.isValidPrefix(engine))
        else {
            engine.reset()
            return nil
        }
        noteSeeded(word, engine: engine)
        return applySeededKey(
            scalar, action: action, word: word, selection: selection, engine: &engine,
            client: client)
    }

    /// D20 "Từ D4 vừa khôi phục sau gõ đúp": the key applies to the remembered composition
    /// instead of the restored word on screen when the result is a valid prefix (D30), in
    /// one replacement of that word; the word restores from the text read (D4 "Mốc khôi
    /// phục"). nil: the key goes on as after any ⌫.
    private mutating func applyToRestoredDouble(
        _ remembered: RestoredDouble, _ scalar: Unicode.Scalar,
        selection: NSRange, engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome? {
        var composition = remembered.composition
        composition.restoreFromAppText(remembered.shown)
        _ = composition.handle(scalar)
        guard composition.isComposing, Self.isValidPrefix(composition) else { return nil }
        engine = composition
        keySeededWord = remembered.shown
        noteSeeded(remembered.shown, engine: engine)
        let outcome = applySeededKey(
            scalar, action: engine.replacement(of: remembered.shown, typed: scalar),
            word: remembered.shown, selection: selection, engine: &engine,
            client: client)
        if let restored = keyRestoredWord, restored.shown == remembered.shown {
            rememberRetyped(
                FirstRetypedKey(
                    word: restored.shown, deleted: restored.deleted, typed: 0, composed: [],
                    double: remembered), engine: engine)
        }
        return outcome
    }

    /// D20 "Gõ lại chữ vừa xoá" past the first key: this key types the next deleted letter
    /// again (the first one when a ⌫ took the first key back), so the typist is typing the
    /// word's own keys: the word on screen becomes what a fresh engine makes of the restored
    /// word and the deleted letters typed again ("defender␣⌫⌫⌫er" → "defender", not "đển").
    /// nil: as usual.
    private mutating func retypeDeletedLetters(
        _ retype: FirstRetypedKey, _ scalar: Unicode.Scalar,
        engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome? {
        guard retype.word.allSatisfy({ $0.isASCII }) else { return nil }
        var again = VietEngine(options: engine.options)
        var target: [Unicode.Scalar] = []
        for key in retype.word + retype.deleted.prefix(retype.typed) + [scalar] {
            switch again.handle(key) {
            case .passThrough:
                target.append(key)
            case .replace(let deleteCount, let insert):
                guard deleteCount <= target.count else { return nil }
                target.removeLast(deleteCount)
                target.append(contentsOf: insert)
            }
        }
        guard again.isComposing, target.count <= TextBuffer.capacity else { return nil }
        if again.lastShown == nil {
            passThroughWord = target
        }
        let outcome = replaceComposed(
            retype.composed, with: target, scalar, by: again, engine: &engine,
            client: client)
        if retype.typed == 0 { rememberRetyped(retype, engine: engine) }
        return outcome
    }

    /// The key right after a ⌫ that took back the key the remembered composition took: it goes
    /// as that key did, on the composition, so the pair leaves the word as if neither was typed
    /// ("nhaamff␣⌫⌫f⌫f" → "nhầm"). nil: the result is not a valid prefix (D30).
    private mutating func reapplyToRestoredDouble(
        _ retype: FirstRetypedKey, _ double: RestoredDouble,
        _ scalar: Unicode.Scalar, engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome? {
        var composition = double.composition
        composition.restoreFromAppText(double.shown)
        _ = composition.handle(scalar)
        guard composition.isComposing, Self.isValidPrefix(composition) else { return nil }
        let target = composition.shown
        let outcome = replaceComposed(
            retype.composed, with: target, scalar, by: composition, engine: &engine,
            client: client)
        if retype.deleted.first == scalar { rememberRetyped(retype, engine: engine) }
        return outcome
    }

    /// The key right after a ⌫ that took the first key back, when it neither goes on the
    /// remembered composition nor types the first deleted letter again: it goes as the first
    /// key after the ⌫ run would on the restored word ("defender␣⌫⌫⌫e⌫a" → "defenda", as
    /// "defender␣⌫⌫⌫a"), the word on screen replaced without a read. As there: the key joins
    /// the word as D20 seeds it, a word that is not Vietnamese takes the key unchanged, and a
    /// key that does not join (exception (a) included) or ends the word follows it.
    private mutating func firstKeyAgain(
        _ retype: FirstRetypedKey, _ scalar: Unicode.Scalar,
        engine: inout VietEngine, client: some InPlaceClient
    ) -> Outcome {
        let word = retype.word
        var next = VietEngine(options: engine.options)
        var target = word + [scalar]
        if VietEngine.endsWord(scalar) {
            let outcome = replaceComposed(
                retype.composed, with: target, scalar, by: next, engine: &engine,
                client: client)
            engine.reset()
            return outcome
        }
        let rule: SeedRule =
            Self.isMarkKey(scalar, method: engine.options.inputMethod) ? .mark : .letter
        if next.seed(displayed: word) {
            let lockedBefore = next.isSpellingLocked
            let action = next.handle(scalar)
            if Self.keyJoins(
                scalar, word: word, action: action, rule: rule, lockedBefore: lockedBefore,
                validPrefix: Self.isValidPrefix(next))
            {
                switch action {
                case .passThrough:
                    target = word + [scalar]
                case .replace(let deleteCount, let insert):
                    guard deleteCount <= word.count else { break }
                    target = word.dropLast(deleteCount) + Array(insert)
                }
                // D33: the engine lets the rest of the word through and shows none of it.
                if next.lastShown == nil { passThroughWord = target }
                return replaceComposed(
                    retype.composed, with: target, scalar, by: next, engine: &engine,
                    client: client)
            }
            next.reset()
            _ = next.handle(scalar)
            target = word + next.shown
        } else {
            next.seedOverflow(shown: word.count)
            _ = next.handle(scalar)
            passThroughWord = target
        }
        return replaceComposed(
            retype.composed, with: target, scalar, by: next, engine: &engine, client: client)
    }

    /// The screen still shows what the ⌫ after the first retyped key left.
    private func showsRetyped(_ retype: FirstRetypedKey, engine: VietEngine) -> Bool {
        engine.isComposing ? engine.shown == retype.composed : retype.composed.isEmpty
    }

    /// Return or Tab right after a ⌫ that took the first key back ends the restored word as the
    /// ⌫ run left it, as if the key and ⌫ were never typed ("defender␣⌫⌫⌫e⌫⏎" → "defend⏎"): the
    /// word on screen replaced without a read, and the key goes to the app. A field that
    /// selects then types keeps the word as shown, as D4 does there.
    private mutating func endTakenBack(
        _ retype: FirstRetypedKey, engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome {
        engine.reset()
        if field.classification == .selectsThenTypes {
            var skipped = Outcome()
            skipped.restoreSkipped = true
            return skipped
        }
        let kept = zip(retype.composed, retype.word).prefix { $0 == $1 }.count
        var result = replace(
            deleteCount: retype.composed.count - kept,
            insert: TextBuffer(retype.word.dropFirst(kept)),
            selection: nil, client: client, word: retype.composed)
        result.consumed = false
        return result
    }

    /// Remembers that the screen holds the first deleted letter typed again, so the next key
    /// may type the second or a ⌫ take it back.
    private mutating func rememberRetyped(_ retype: FirstRetypedKey, engine: VietEngine) {
        guard engine.isComposing, engine.lastShown != nil else { return }
        var again = retype
        again.typed = 1
        again.composed = engine.shown
        firstRetypedKey = again
    }

    /// Replaces `composed`, the word on screen, with `target`, the word of `new`, which the
    /// engine takes: in one replacement, or the key typed at the caret when that is all it adds.
    private mutating func replaceComposed(
        _ composed: [Unicode.Scalar], with target: [Unicode.Scalar],
        _ scalar: Unicode.Scalar, by new: VietEngine,
        engine: inout VietEngine, client: some InPlaceClient
    ) -> Outcome {
        let kept = zip(composed, target).prefix { $0 == $1 }.count
        let deleteCount = composed.count - kept
        engine = new
        noteSeeded(target, engine: engine)
        if deleteCount == 0 && Array(target.dropFirst(kept)) == [scalar] {
            tracker.typedAtCaret(String(Character(scalar)))
            return Outcome(consumed: typeCharacter(scalar, client: client))
        }
        var result = replace(
            deleteCount: deleteCount, insert: TextBuffer(target.dropFirst(kept)), selection: nil,
            client: client, word: composed)
        if result.kind == .mismatch || result.kind == .unsupported {
            result.consumed = typeAlone(scalar, engine: &engine, client: client)
        }
        return result
    }

    /// D20 "Gõ lại chữ vừa xoá": the restored `word` left on screen is its own keys (D4), so
    /// the key goes on as if every key were typed again: a fresh engine takes the word and the
    /// key, in one replacement of the word ("ddungsg␣⌫⌫⌫s" → "đúng"; "their␣⌫⌫⌫i" → "thei").
    /// nil: the word is not keys; the key goes on as after any ⌫.
    private mutating func retypeRestoredWord(
        _ word: [Unicode.Scalar], _ scalar: Unicode.Scalar,
        selection: NSRange, engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome? {
        guard word.allSatisfy({ $0.isASCII }) else { return nil }
        var again = VietEngine(options: engine.options)
        for key in word { _ = again.handle(key) }
        _ = again.handle(scalar)
        guard again.isComposing else { return nil }
        // D33: past the longest syllable every key goes in unchanged.
        guard again.lastShown != nil else {
            return continueForeignWord(
                word, scalar, location: selection.location, engine: &engine, client: client)
        }
        engine = again
        keySeededWord = word
        noteSeeded(word, engine: engine)
        let outcome = applySeededKey(
            scalar, action: engine.replacement(of: word, typed: scalar), word: word,
            selection: selection, engine: &engine, client: client)
        if let restored = keyRestoredWord {
            rememberRetyped(
                FirstRetypedKey(
                    word: word, deleted: restored.deleted, typed: 0, composed: [], double: nil),
                engine: engine)
        }
        return outcome
    }

    /// What to remember when a word end with `deleteCount` and `insert` (the word's part,
    /// without the ending character) restored `ending`'s word past a double key; nil
    /// otherwise.
    static func restoredDouble(
        _ ending: VietEngine, word: [Unicode.Scalar], deleteCount: Int,
        insert: [Unicode.Scalar]
    ) -> RestoredDouble? {
        guard let letters = ending.lettersThroughDroppedDouble, let double = ending.droppedDouble,
            deleteCount <= word.count
        else { return nil }
        let shown = Array(word.dropLast(deleteCount)) + insert
        guard !shown.isEmpty else { return nil }
        return RestoredDouble(
            composition: ending, shown: shown, endings: 1, letters: letters, double: double)
    }

    /// `passThroughWord` after `scalar` and the engine's `action` on it. `word`: the word shown
    /// before the key when the engine tracked it, so the key started the pass-through state.
    static func passThroughWord(
        after scalar: Unicode.Scalar, action: Action, word: [Unicode.Scalar]?,
        before: [Unicode.Scalar]?
    ) -> [Unicode.Scalar]? {
        var next: [Unicode.Scalar]
        if let word {
            switch action {
            case .replace(let deleteCount, let insert):
                guard deleteCount <= word.count else { return nil }
                next = Array(word.dropLast(deleteCount)) + Array(insert)
            case .passThrough:
                next = word + [scalar]
            }
        } else {
            guard let before, case .passThrough = action else { return nil }
            next = before + [scalar]
        }
        return next.count <= passThroughWordLimit ? next : nil
    }

    /// What to remember when a word end with `deleteCount` and `insert` (the word's part,
    /// without the ending character) left `ending`'s word as typed (D4); nil otherwise.
    static func restoredWord(
        _ ending: VietEngine, word: [Unicode.Scalar], deleteCount: Int,
        insert: [Unicode.Scalar]
    ) -> RestoredWord? {
        guard ending.wordEndRestores, deleteCount <= word.count else { return nil }
        let shown = Array(word.dropLast(deleteCount)) + insert
        return shown.isEmpty ? nil : RestoredWord(shown: shown)
    }

    /// The text `seedWord` reads before `location`: `alreadyRead` when the caller has it,
    /// else one read. nil: nothing usable.
    private mutating func textForSeed(
        before location: Int, alreadyRead: String?,
        client: some InPlaceClient
    ) -> String? {
        if let alreadyRead {
            // Shorter than `readLength` when rebuilt from a late answer (`answerForRead`).
            return alreadyRead.utf16.count <= location ? alreadyRead : nil
        }
        guard !readUnavailable else { return nil }
        return readBefore(location, client: client)
    }

    /// Sends what the engine made of the key on the seeded `word` before `selection`.
    private mutating func applySeededKey(
        _ scalar: Unicode.Scalar, action: Action, word: [Unicode.Scalar],
        selection: NSRange, engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome {
        switch action {
        case .passThrough:
            // D20 does not apply ("viet" + j → "vietj"); the engine keeps the word, so the
            // next keys continue it (the seed is the D4 baseline).
            return typeIntoSeededWord(scalar, location: selection.location, client: client)
        case .replace(let deleteCount, let insert):
            guard deleteCount <= word.count else {
                reset(engine: &engine)
                return Outcome(consumed: false, kind: .mismatch)
            }
            var result = replace(
                deleteCount: deleteCount, insert: insert, selection: selection, client: client)
            // `.insert`: the key only added to the word read, already written at the caret.
            if result.kind == .replace || result.kind == .insert {
                result.kind = .seed
            } else {
                reset(engine: &engine)
                result.consumed = false
            }
            if !engine.isComposing { tracker.invalidate() }
            return result
        }
    }

    /// Whether the key, applied with `action` to the seeded `word`, belongs to it: D20 and
    /// its exceptions (a) and (c), D20 "Chữ cái gõ sát chữ có sẵn" for a letter. A word
    /// locked by spelling before the key is not Vietnamese and takes every key (exception
    /// (b), which wins over (a)); a re-sync always joins. `validPrefix`: the word after the
    /// key (`isValidPrefix`).
    private static func keyJoins(
        _ key: Unicode.Scalar, word: [Unicode.Scalar], action: Action, rule: SeedRule,
        lockedBefore: Bool, validPrefix: Bool
    ) -> Bool {
        guard rule != .resync, !lockedBefore else { return true }
        if startsNewWord(key, after: word) {
            // A mark key that changed the word added no letter.
            guard rule == .mark, case .replace(let deleteCount, _) = action, deleteCount > 0 else {
                return false
            }
        }
        if validPrefix { return true }
        switch rule {
        case .resync:
            return true
        case .letter:
            return false
        case .mark:
            // (c): a mark key that was not applied starts a new word; a double key (D26) was.
            if case .passThrough = action { return false }
            return true
        }
    }

    /// The engine's word is the app's text: a word locked by spelling needs no D11 check
    /// against it (`checkLockedWord`).
    private mutating func noteSeeded(_ word: [Unicode.Scalar], engine: VietEngine) {
        if engine.isSpellingLocked { checkedLockedWord = true }
        #if DEBUG
            lastSeededWord = word
        #endif
    }

    /// The key goes into the seeded word unchanged, typed at the caret (N3).
    private mutating func typeIntoSeededWord(
        _ scalar: Unicode.Scalar, location: Int,
        client: some InPlaceClient
    ) -> Outcome {
        let consumed = typeCharacter(scalar, client: client)
        tracker.didReplace(
            NSRange(location: location, length: 0), text: String(Character(scalar)), atCaret: true)
        return Outcome(consumed: consumed, kind: .seedPass)
    }

    /// D20 exception (a): an upper-case key after a word that ends with a lower-case letter.
    static func startsNewWord(_ key: Unicode.Scalar, after word: [Unicode.Scalar]) -> Bool {
        guard Character(key).isUppercase else { return false }
        var view = String.UnicodeScalarView()
        view.append(contentsOf: word)
        // The last character, not scalar: decomposed text ends with a mark.
        return String(view).last?.isLowercase == true
    }

    /// D20 exception (b) for a word `seed` cannot take: if it is all letters, the key and the
    /// rest of the word go in unchanged (D33's state, `VietEngine.seedOverflow`) until the
    /// word ends. nil: not letters ("abc123"), the key starts a new word.
    /// `whole`: the read holds the whole word.
    private mutating func continueForeignWord(
        _ word: [Unicode.Scalar], _ scalar: Unicode.Scalar, location: Int,
        whole: Bool = true, engine: inout VietEngine,
        client: some InPlaceClient
    ) -> Outcome? {
        guard word.allSatisfy({ CharacterSet.letters.contains($0) }) else {
            engine.reset()
            return nil
        }
        var view = String.UnicodeScalarView()
        view.append(contentsOf: word)
        // Characters, as the app's Delete removes them. Fewer than the real word when the
        // read is cut: the state then ends early and the next key reads again.
        engine.seedOverflow(shown: String(view).count)
        guard case .passThrough = engine.handle(scalar) else {
            engine.reset()
            return nil
        }
        passThroughWord = whole ? word + [scalar] : nil
        #if DEBUG
            lastSeededWord = word
        #endif
        return typeIntoSeededWord(scalar, location: location, client: client)
    }

    /// The letters (with combining marks, digits) at the end of `text`.
    static func trailingWord(_ text: String) -> [Unicode.Scalar] {
        var word: [Unicode.Scalar] = []
        for scalar in text.unicodeScalars.reversed() {
            guard CharacterSet.alphanumerics.contains(scalar) else { break }
            word.append(scalar)
        }
        word.reverse()
        return word
    }

    // MARK: - Client calls

    /// The client's `selectedRange`, the only way in-place mode asks for it: an unusable
    /// answer is NSNotFound from here on (D18).
    static func selectedRange(of client: some InPlaceClient) -> NSRange {
        ClientRange.sanitized(client.selectedRange())
    }

    /// The client's answer, with the range of a replacement it is still applying read as the
    /// caret before that replacement (`CursorTracker.caretBeforeReplacing`).
    private mutating func currentAnswer(of client: some InPlaceClient) -> NSRange {
        let answer = Self.selectedRange(of: client)
        keyAnswer = answer
        typedSinceAnswer = []
        guard let caret = tracker.caretBeforeReplacing(answer) else { return answer }
        answeredMidReplacement = true
        return NSRange(location: caret, length: 0)
    }

    /// The key's `selectedRange`, waiting for a ⌫ the app has not applied yet when armed
    /// (N3 "Ngoại lệ sau ⌫ chưa áp"; `docs/internal/Architecture.md`, "Chờ ⌫ chưa áp").
    ///
    /// An answer at the caret before that ⌫ cannot tell Safari, which still holds the ⌫ in
    /// WebKit's key queue, from Chrome, whose cache answers late with the ⌫ already queued
    /// ahead in the page. So it asks again every `backspaceWaitStep` until the answer moves
    /// or `backspaceWaitLimit` passes, then goes on with the latest answer. Only the first
    /// `selectedRange` of a key can wait.
    private mutating func askSelection(client: some InPlaceClient) -> NSRange {
        var answer = currentAnswer(of: client)
        guard let wait = armedBackspaceWait else { return answer }
        armedBackspaceWait = nil
        let pending = wait.pending
        // A run of steps may answer with only its first keys applied.
        guard !wait.isApplied(answer) else { return answer }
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
        keyWait = BackspaceWait(asks: asks, waited: client.waitClock - start, applied: applied)
        // Only a key known to change the answer tells: a move key may leave the caret where it was.
        if answer == pending, wait.applied != nil, wait.moves == 0 {
            answersStillWhileWaiting = true
        }
        return answer
    }

    /// Applies `.replace` with exactly one `insertText` (N3), asking `selectedRange` unless
    /// this key already did (`selection`). `word`: the engine's word before this key, when
    /// the answer may be checked for a late app (`replaceIfLate`); `keyOnWord`: the engine
    /// before this key and the key, when the word may span an unseen word end.
    private mutating func replace(
        deleteCount: Int, insert: TextBuffer, selection known: NSRange?,
        client: some InPlaceClient, word: [Unicode.Scalar]? = nil,
        keyOnWord: (engine: VietEngine, key: Unicode.Scalar)? = nil
    ) -> Outcome {
        if deleteCount == 0 {
            insertAtCursor(insert, client: client)
            return Outcome(consumed: true, kind: .insert)
        }
        // Engine letters are BMP scalars, so deleteCount scalars are deleteCount UTF-16
        // units, also for a word seeded from decomposed text.
        let selection = known ?? lockedCheckSelection ?? askSelection(client: client)
        if !readProvedLate, let followed = tracker.followed.caret,
            selection == NSRange(location: followed, length: 0)
        {
            tracker.answeredOnTime()
            if tracker.coordinates == .heldText { keyHeld.answer = .now }
        }
        let text = insert.description
        var attempt = Attempt(
            deleteCount: deleteCount, selection: selection, predictedCaret: tracker.predictedCaret,
            followedCaret: tracker.followed.caret, inHeldText: tracker.coordinates == .heldText,
            insertedLength: text.utf16.count)
        #if DEBUG
            attempt.noteHistory(tracker.followed)
        #endif
        if let word,
            let late = replaceIfLate(
                deleteCount: deleteCount, text: text, selection: selection,
                word: word, keyOnWord: keyOnWord, attempt: &attempt, client: client)
        {
            return late
        }
        return replaceAtAnswer(
            selection, deleteCount: deleteCount, text: text, attempt: attempt, client: client)
    }

    /// D11 "App trả lời chậm": when the answer is not the followed caret, one read at the
    /// answer (N3) may show the app has not applied the latest edits yet; the key then
    /// replaces at the followed caret, which the app reaches as it applies everything in
    /// order. The same read may show the client holds only the word before the caret
    /// (`CursorTracker.heldTextShown`), or a word end the input method never saw
    /// (`UnseenWordEnd`). nil: the answer stands.
    private mutating func replaceIfLate(
        deleteCount: Int, text: String, selection: NSRange, word: [Unicode.Scalar],
        keyOnWord: (engine: VietEngine, key: Unicode.Scalar)?,
        attempt: inout Attempt, client: some InPlaceClient
    ) -> Outcome? {
        guard !readUnavailable, let followed = tracker.followed.caret, followed >= deleteCount,
            selection.length == 0, selection.location != NSNotFound, selection.location >= 0,
            selection.location != followed
        else { return nil }
        let read =
            lateRead?.location == selection.location
            ? lateRead?.text : readBefore(selection.location, client: client)
        lateRead = (selection.location, read)
        #if DEBUG
            attempt.proofTail = tracker.followed.typedBeforeCaret.count
            attempt.proofEdits = tracker.followed.edits.count
            attempt.proofBurst = tracker.lateness.editsInBurst
        #endif
        guard let read else { return nil }
        let units = Array(read.utf16)
        #if DEBUG
            attempt.proofRead = units.count
            attempt.proofWordAtAnswer = Self.word(in: units) == word ? 1 : 0
            attempt.noteReadTail(units, typed: tracker.followed.typedBeforeCaret)
        #endif
        if tracker.isStillProvedLate(selection, read: units) {
            return replaceAtFollowed(
                followed, deleteCount: deleteCount, text: text, kind: .lateSame,
                attempt: attempt, client: client)
        }
        let proof = tracker.prove(
            units, at: selection, inWord: true, accept: { Self.word(in: $0) == word })
        #if DEBUG
            attempt.proofRebuilt = proof.text?.count ?? -1
            attempt.noteProof(proof)
        #endif
        if tracker.coordinates == .heldText {
            return replaceInHeldText(
                deleteCount: deleteCount, text: text, selection: selection, read: units,
                proof: proof, word: word, attempt: attempt, client: client)
        }
        // A proof lacking every edit since an anchor taken after a shortcut compares nothing
        // the app holds against what was typed: the text read places the caret first.
        let provedLate = proof.text.map { $0.count >= deleteCount } ?? false
        let provedFromAnchorOnly =
            tracker.anchoredAfterShortcut && proof.edits == tracker.followed.edits.count
        if !provedLate || provedFromAnchorOnly,
            let resolved = tracker.resolveAfterShortcut(
                units, at: selection,
                word: Array(String(String.UnicodeScalarView(word)).utf16),
                accept: { Self.endsWithWord($0, word) })
        {
            return replaceAfterShortcut(
                resolved, deleteCount: deleteCount, text: text, word: word,
                attempt: attempt, client: client)
        }
        tracker.noteLateProof(of: selection, read: units, proved: provedLate)
        if provedLate {
            return replaceAtFollowed(
                followed, deleteCount: deleteCount, text: text, kind: .late,
                attempt: attempt, client: client)
        }
        if let keyOnWord,
            let unseenEnd = endWordAtUnseenBoundary(
                keyOnWord, selection: selection, read: units,
                attempt: attempt, client: client)
        {
            return unseenEnd
        }
        if let match = tracker.heldTextShown(units, at: selection, cacheForm: false) {
            tracker.useHeldText()
            noteHeld(match, switched: .held)
            attempt.followedCaret = tracker.followed.caret
            attempt.inHeldText = true
            if let caret = tracker.followed.caret, caret >= deleteCount {
                return replaceAtFollowed(
                    caret, deleteCount: deleteCount, text: text,
                    kind: match.lacking == 0 ? .replace : .late, attempt: attempt, client: client)
            }
            return nil
        }
        // The first replacement of a word, a little behind, without the whole word before it
        // (which an app that edited the text before the word would show): taking the answer
        // would replace the letter before the word.
        let behind = followed - selection.location
        if tracker.predictedCaret == nil, behind >= 1,
            behind <= CursorTracker.LatenessBudget.humanPaceEdits,
            Self.word(in: units) != word
        {
            return replaceAtFollowed(
                followed, deleteCount: deleteCount, text: text, kind: .lateGuess,
                attempt: attempt, client: client)
        }
        if isStaleInBurst(selection, read: units, word: word) {
            return replaceAtFollowed(
                followed, deleteCount: deleteCount, text: text, kind: .lateBurst,
                attempt: attempt, client: client)
        }
        return nil
    }

    /// D11 "Sau phím tắt": the text read put the caret anchored after a shortcut elsewhere
    /// (`CursorTracker.resolveAfterShortcut`). The key replaces at the app's caret; where a
    /// late ⌘A typed over the start of the word, the whole word replaces what is left of it.
    private mutating func replaceAfterShortcut(
        _ resolved: CursorTracker.ShortcutResolution, deleteCount: Int,
        text: String, word: [Unicode.Scalar], attempt: Attempt,
        client: some InPlaceClient
    ) -> Outcome? {
        guard let followed = tracker.followed.caret else { return nil }
        let caret = followed + resolved.offset
        var attempt = attempt
        attempt.followedCaret = caret
        guard let kept = resolved.kept else {
            tracker.moveFollowed(by: resolved.offset)
            guard tracker.followed.caret == caret, caret >= deleteCount else { return nil }
            return replaceAtFollowed(
                caret, deleteCount: deleteCount, text: text, kind: .afterShortcut,
                attempt: attempt, client: client)
        }
        guard deleteCount <= word.count, caret >= kept else { return nil }
        tracker.restart(at: caret)
        let whole = String(String.UnicodeScalarView(word.dropLast(deleteCount))) + text
        return replaceAtFollowed(
            caret, deleteCount: kept, text: whole, kind: .restoreStart,
            attempt: attempt, client: client)
    }

    /// The word at the end of `units` is `word`, or ends with it when D20 started `word` right
    /// after other letters ("a" + "erica").
    static func endsWithWord(_ units: [UInt16], _ word: [Unicode.Scalar]) -> Bool {
        let read = Self.word(in: units)
        return read.count >= word.count && read.suffix(word.count).elementsEqual(word)
    }

    /// An answer `prove` could not show late is still stale in a burst
    /// (`LatenessBudget.editsInBurst`) when it is from before every edit kept
    /// (`FollowedText.isBeforeHistory`), unless `read` ends with the whole `word`: the app
    /// then changed the text before the word (autocorrect, smart dashes). While the history
    /// reaches the answer, a failed proof stands, as in a client that ignores the replacement
    /// range (D43).
    private func isStaleInBurst(_ selection: NSRange, read: [UInt16], word: [Unicode.Scalar])
        -> Bool
    {
        tracker.lateness.keyInBurst && selection.length == 0
            && tracker.followed.isBeforeHistory(selection.location) && Self.word(in: read) != word
    }

    /// `replaceIfLate` once the client holds only the word before the caret: the range comes
    /// from the followed caret, and an answer elsewhere is only checked (D11 "Ô chỉ giữ từ
    /// trước con trỏ").
    private mutating func replaceInHeldText(
        deleteCount: Int, text: String, selection: NSRange, read: [UInt16],
        proof: CursorTracker.LateProof, word: [Unicode.Scalar],
        attempt: Attempt, client: some InPlaceClient
    ) -> Outcome? {
        let inWord = tracker.predictedCaret != nil
        if let rebuilt = proof.text, rebuilt.count >= deleteCount,
            let caret = tracker.followed.caret
        {
            keyHeld.answer = proof.form == .cache ? .cache : .before
            keyHeld.lacking = proof.edits
            return replaceAtFollowed(
                caret, deleteCount: deleteCount, text: text, kind: .late,
                attempt: attempt, client: client)
        }
        if tracker.showsDocument(read, at: selection) {
            tracker.useDocumentCoordinates()
            keyHeld.switched = .doc
            return inWord ? mismatch(attempt) : nil
        }
        let answer = selection.location
        // The word being typed, whole, with other units of a word before it than the tracker
        // took (`editor.wordSeparators` set otherwise): the text the client holds now.
        if answer >= deleteCount, read.count == min(answer, Self.readLength),
            read.allSatisfy({ HeldText.isWordUnit($0) }),
            Self.word(in: read) == word
        {
            tracker.anchor(at: answer)
            tracker.learnHeldText(read, at: answer)
            keyHeld.answer = .anchor
            return replaceAtFollowed(
                answer, deleteCount: deleteCount, text: text, kind: .replace,
                attempt: attempt, client: client)
        }
        keyHeld.answer = HeldCheck.Answer.none
        if inWord { return mismatch(attempt) }
        if !tracker.lateness.keyInBurst {
            // A pause: the client may have changed the text, as at a word start in a document.
            tracker.anchor(at: answer)
            tracker.learnHeldText(read, at: answer)
            return nil
        }
        // In a burst (`LatenessBudget.editsInBurst`) the answer is too late to show; the held
        // text is still the one followed.
        guard let caret = tracker.followed.caret, caret >= deleteCount else {
            return mismatch(attempt)
        }
        return replaceAtFollowed(
            caret, deleteCount: deleteCount, text: text, kind: .lateGuess,
            attempt: attempt, client: client)
    }

    private func mismatch(_ attempt: Attempt) -> Outcome {
        var result = Outcome(consumed: false, kind: .mismatch)
        result.attempt = attempt
        return result
    }

    private mutating func noteHeld(
        _ match: CursorTracker.HeldMatch, switched: HeldCheck.Switch? = nil
    ) {
        keyHeld.answer = match.lacking == 0 ? .now : (match.form == .cache ? .cache : .before)
        keyHeld.lacking = match.lacking
        keyHeld.switched = switched
    }

    /// Replaces at the range `CursorTracker.plan` makes of the app's answer.
    private mutating func replaceAtAnswer(
        _ selection: NSRange, deleteCount: Int, text: String, attempt: Attempt,
        client: some InPlaceClient
    ) -> Outcome {
        var result = Outcome(consumed: true)
        var attempt = attempt
        switch tracker.plan(selection: selection, deleteCount: deleteCount) {
        case .replace(let range):
            attempt.replacement = range
            client.insertText(text, replacementRange: range)
            typedSinceAnswer = []
            tracker.didReplace(range, text: text)
            probeField(after: range, text: text, client: client)
            result.kind = .replace
        case .unsupported:
            result.kind = .unsupported
            result.consumed = false
        case .mismatch:
            result.kind = .mismatch
            result.consumed = false
        }
        result.attempt = attempt
        return result
    }

    /// Replaces the last `deleteCount` units before `followed` with `text`. The range ends at
    /// `followed` even when the end of the word does not change: VS Code (EditContext) and
    /// Firefox move the caret to the end of the replaced range, so a range ending before the
    /// caret would put the next key inside the word.
    private mutating func replaceAtFollowed(
        _ followed: Int, deleteCount: Int, text: String,
        kind: PerfLog.Kind, attempt: Attempt,
        client: some InPlaceClient
    ) -> Outcome {
        let range = NSRange(location: followed - deleteCount, length: deleteCount)
        client.insertText(text, replacementRange: range)
        typedSinceAnswer = []
        tracker.didReplace(range, text: text)
        probeField(after: range, text: text, client: client)
        var result = Outcome(consumed: true, kind: kind)
        result.attempt = attempt
        result.attempt?.replacement = range
        return result
    }

    /// While the field is unclassified, asks `selectedRange` once more right after `text`
    /// replaced `range` (`FieldReplacement`). The answer only classifies the field: the
    /// tracker never sees it.
    private mutating func probeField(after range: NSRange, text: String, client: some InPlaceClient)
    {
        guard field.isProbing else { return }
        let answer = ClientRange.sanitized(client.selectedRangeAfterReplacement())
        keyProbe = field.note(
            answer: answer, answerBefore: keyAnswer, replaced: range,
            insertedLength: text.utf16.count)
    }

    /// N3 "Ngoại lệ dò loại ô": while the field is unclassified, a key that only adds `added`
    /// at the caret, after which the word would change if it ended now, replaces the last unit
    /// of `word` with that unit plus `added`, so the probe (`FieldReplacement`) runs before a
    /// Return or Tab restore. Once per activation. nil: the key goes in at the caret, also when
    /// the answer leaves no place to replace.
    private mutating func probeFieldEarly(
        adding added: TextBuffer, word: [Unicode.Scalar]?, engine: VietEngine,
        client: some InPlaceClient
    ) -> Outcome? {
        guard field.isProbing, !probedEarly, let word, let last = word.last, engine.lastShown != nil
        else {
            return nil
        }
        var ending = engine
        guard case .replace = ending.endWord() else { return nil }
        probedEarly = true
        let result = replace(
            deleteCount: 1, insert: TextBuffer([last] + Array(added)), selection: nil,
            client: client, word: word)
        return result.kind == .mismatch || result.kind == .unsupported ? nil : result
    }

    /// One read of up to `readLength` UTF-16 units before `location` (D11, D20). nil: the
    /// client gave no text (counted, `failedReadLimit`), or text of another length, which
    /// means the range split a surrogate pair or the client answered another range
    /// (IMKInputSession.h; D18).
    private mutating func readBefore(_ location: Int, client: some InPlaceClient) -> String? {
        let count = min(location, Self.readLength)
        guard count > 0 else { return "" }
        guard let text = client.text(in: NSRange(location: location - count, length: count)) else {
            readFailed()
            return nil
        }
        readGaveText()
        return text.utf16.count == count ? text : nil
    }

    /// The word at the end of `units`, precomposed, as the engine holds it.
    static func word(in units: [UInt16]) -> [Unicode.Scalar] {
        trailingWord(String(decoding: units, as: UTF16.self).precomposedStringWithCanonicalMapping)
    }

    /// Inserts a character the engine leaves as typed at the caret (N3, "Vì sao Dấu tự chèn
    /// ký tự"); whether the key is consumed. The caller records the edit in `tracker`.
    private mutating func typeCharacter(_ scalar: Unicode.Scalar, client: some InPlaceClient)
        -> Bool
    {
        prepareToTypeAtCaret(client: client)
        typedSinceAnswer += String(Character(scalar)).utf16
        client.insertText(
            String(Character(scalar)),
            replacementRange: NSRange(location: NSNotFound, length: NSNotFound))
        return true
    }

    /// Text typed at the caret asks nothing (N3) but in two cases, with one `selectedRange`.
    /// When armed it waits as `askSelection` does: a ⌫ still queued in WebKit behind it would
    /// delete the text instead. After a shortcut with no caret followed, in a client that gives
    /// positions (D18), the answer anchors the caret (D11 "Sau phím tắt").
    private mutating func prepareToTypeAtCaret(client: some InPlaceClient) {
        let anchors = shortcutSinceAnswer && tracker.followed.caret == nil && !readUnavailable
        guard armedBackspaceWait != nil || anchors else { return }
        let answer = askSelection(client: client)
        guard anchors else { return }
        shortcutSinceAnswer = false
        guard answer.length == 0, answer.location != NSNotFound, answer.location >= 0 else {
            return
        }
        tracker.anchor(at: answer.location, afterShortcut: true)
    }

    /// Inserts at the current selection without asking where it is (deleteCount 0).
    private mutating func insertAtCursor(_ insert: TextBuffer, client: some InPlaceClient) {
        prepareToTypeAtCaret(client: client)
        let text = insert.description
        client.insertText(text, replacementRange: NSRange(location: NSNotFound, length: NSNotFound))
        typedSinceAnswer += text.utf16
        tracker.didInsertAtCursor(text)
    }
}
