import DauEngine
import DauShared
import Foundation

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
    /// D46 on for this client. Set as `addMarksEnabled` is.
    public var capitalizesSentences = false {
        didSet {
            if capitalizesSentences != oldValue { wordState.textBefore = TextBeforeWord() }
        }
    }

    /// D47 on for this client: the setting of macOS. Set as `addMarksEnabled` is.
    public var twoSpacesMakeFullStop = false

    public init() {}

    var tracker = CursorTracker()
    var thisKey = KeyState()
    var lastKey = LastKey()
    var wordState = WordState()
    var activation = ActivationState()

    /// What the app does with Return and Tab; the owner sets it after `activate` and keeps it
    /// (`WordEndDeliveries`).
    public var wordEndDelivery: WordEndDelivery {
        get { activation.wordEndDelivery }
        set { activation.wordEndDelivery = newValue }
    }

    /// Failed reads in a row after which nothing is read until the next `activate` (N3).
    /// One is not enough: an app may fail once and give text again.
    static let failedReadLimit = 2
    var readUnavailable: Bool { activation.failedReads >= Self.failedReadLimit }

    mutating func readFailed() { activation.failedReads += 1 }
    mutating func readGaveText() { activation.failedReads = 0 }

    static let passThroughWordLimit = 64

    /// UTF-16 units read before the caret: the longest word the engine tracks (D33) is at
    /// most 13 scalars decomposed, and one more shows whether the word goes on past the read.
    static let readLength = 16

    /// A key less than this after the previous key or click came in a burst, faster than a person
    /// types (D11, D13; the pace is measured in Compatibility.md section 4.2). In a burst the
    /// D11 re-sync needs an answer that shows every key typed since the previous one
    /// (`showsKeysTypedSinceAnswer`); the D20 read and the late-answer proof need no pause.
    static let settleInterval: TimeInterval = 0.05

    #if DEBUG
        /// The word the last `seedWord` seeded.
        var lastSeededWord: [Unicode.Scalar] = []
        /// An engine that never read the text, fed the keys of the seeded word:
        /// `Outcome.seedDiffers` compares the real engine with `shadowPrefix` + its word.
        @Boxed var shadow: VietEngine? = nil
        var shadowPrefix: [Unicode.Scalar] = []
        @Boxed var pendingShadow: VietEngine? = nil
    #endif

    // MARK: - Session events

    /// Forget the word without restoring it (D4) and what precedes the caret.
    public mutating func reset(engine: inout VietEngine) {
        engine.reset()
        tracker.invalidate()
        wordState = WordState()
        lastKey = LastKey()
    }

    /// A click (or any non-key event that moves the caret) at `time`.
    public mutating func noteEvent(at time: TimeInterval?) {
        if let time { activation.lastEventTime = time }
        activation.shortcutSinceAnswer = nil
        wordState.typedSinceAnswer.clear()
        lastKey = LastKey()
    }

    /// A click the client did not tell of (`UnseenClick`): the caret may be anywhere, as after one it told
    /// of. AppKit and WebKit tell of every click in their text, so there it was on a menu or a button and
    /// the word goes on.
    public mutating func clickedUnseen(engine: inout VietEngine, client: some InPlaceClient) {
        guard learnAnswers(of: client) == .late else { return }
        reset(engine: &engine)
        noteEvent(at: nil)
    }

    /// New activation (or another client): the client may give text again.
    public mutating func activate() {
        activation = ActivationState()
        tracker.answers = .late
        wordState.typedSinceAnswer.clear()
        lastKey = LastKey()
    }
}
