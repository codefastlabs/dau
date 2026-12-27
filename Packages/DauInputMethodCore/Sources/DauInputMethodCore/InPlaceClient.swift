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
    /// The field applies each key before the next one reaches the input method, so its answers are
    /// never late (D11 "App trả lời chậm"): AppKit's own text view (`AppKitText`).
    var answersAtOnce: Bool { get }
    /// `selectedRange` asked right after a replacement to classify the field
    /// (`FieldReplacement`), so a client can time it apart from the key's own ask.
    func selectedRangeAfterReplacement() -> NSRange
}

extension InPlaceClient {
    public var answersAtOnce: Bool { false }
    public func selectedRangeAfterReplacement() -> NSRange { selectedRange() }
}
