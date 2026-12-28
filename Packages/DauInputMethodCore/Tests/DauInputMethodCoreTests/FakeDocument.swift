import Foundation

@testable import DauInputMethodCore

/// A text document seen through `IMKTextInput` with document access (TSMDocumentAccess),
/// cursor at the end unless moved. Records every call so the tests can check N3.
///
/// It answers at once from its text. What a real app was logged to answer instead is replayed
/// with `loggedSelections` and `oddText`; the test names the run it comes from.
final class FakeDocument: InPlaceClient {
    enum Call: Equatable {
        case selectedRange
        case read(NSRange)
        case insert(String, NSRange?)
    }

    var text = ""
    var cursor: Int
    var calls: [Call] = []
    /// Answer `text(in:)` with nil (no document access for text).
    var noText = false
    /// Answer `selectedRange` with NSNotFound (no document access at all).
    var noAccess = false
    /// Answer `text(in:)` with this instead (odd client, D18; text an app was logged to give).
    var oddText: String?
    /// Length of the selection ending at the cursor that `selectedRange` reports; text
    /// inserted at the caret replaces it.
    var selectionLength = 0

    /// The next answers of `selectedRange`, one per ask, before it answers from the text again.
    var loggedSelections: [NSRange] = []
    /// Current time of the scripted session.
    var now: TimeInterval = 0

    /// The field is AppKit's own text view, or a page of WebKit (`FieldAnswers`).
    var isAppKitText = false
    var isWebKitPage = false
    /// How often the input method asked for that.
    var fieldAsks = 0
    /// ⌫s the app spends on something of its own, as Spotlight on a suggestion the input method
    /// is not told of: the text and the caret stay (Compatibility.md 5.16).
    var spentBackspaces = 0

    init(_ text: String = "") {
        self.text = text
        cursor = text.utf16.count
    }

    var attributesForMarkedText: [String] {
        fieldAsks += 1
        if isAppKitText { return ["NSFont", "NSLanguage", "NSTextAlternatives"] }
        return isWebKitPage ? ["NSTextAlternatives"] : ["NSUnderline"]
    }
    /// How older versions of the input method ask it (`TypingChangeTests`).
    var answersAtOnce: Bool {
        fieldAsks += 1
        return isAppKitText
    }

    /// The input method waits (N3 "Ngoại lệ sau ⌫ chưa áp"): the session clock moves on.
    func pause(_ seconds: TimeInterval) { now += seconds }
    var waitClock: TimeInterval { now }

    func selectedRange() -> NSRange {
        calls.append(.selectedRange)
        if noAccess { return NSRange(location: NSNotFound, length: NSNotFound) }
        if !loggedSelections.isEmpty { return loggedSelections.removeFirst() }
        return NSRange(location: cursor - selectionLength, length: selectionLength)
    }

    func text(in range: NSRange) -> String? {
        calls.append(.read(range))
        if noText { return nil }
        if let oddText { return oddText }
        let utf16 = Array(text.utf16)
        guard range.location >= 0, range.location + range.length <= utf16.count else { return nil }
        return String(
            decoding: utf16[range.location..<(range.location + range.length)], as: UTF16.self)
    }

    func insertText(_ string: String, replacementRange: NSRange) {
        let range: NSRange
        if replacementRange.location == NSNotFound {
            range = NSRange(location: cursor - selectionLength, length: selectionLength)
            calls.append(.insert(string, nil))
        } else {
            range = replacementRange
            calls.append(.insert(string, replacementRange))
        }
        let ns = NSMutableString(string: text)
        ns.replaceCharacters(in: range, with: string)
        text = ns as String
        cursor = range.location + string.utf16.count
        selectionLength = 0
    }

    /// macOS autocorrect (D4 "Giới hạn đã biết", D20 "Từ hệ thống vừa sửa"): right after a
    /// word-ending character, the app replaces the word before it with `word`, behind the
    /// input method's back. The cursor stays after the character.
    func autocorrect(to word: String) {
        let before = String(decoding: Array(text.utf16)[..<cursor], as: UTF16.self)
        let after = String(decoding: Array(text.utf16)[cursor...], as: UTF16.self)
        var head = before.unicodeScalars
        guard let ending = head.popLast() else { return }
        while let last = head.last, CharacterSet.alphanumerics.contains(last) { head.removeLast() }
        let corrected = String(head) + word + String(Character(ending))
        text = corrected + after
        cursor = corrected.utf16.count
    }

    /// What the app types for an end-word key (Return; "\t" for Tab).
    var endWordText = "\n"

    /// What the app does with a key the input method did not consume.
    func defaultAction(_ route: KeyRoute) {
        switch route {
        case .character(let c):
            insertText(
                String(Character(c)),
                replacementRange: NSRange(location: NSNotFound, length: NSNotFound))
            calls.removeLast()
        case .backspace:
            if spentBackspaces > 0 {
                spentBackspaces -= 1
                return
            }
            guard cursor > 0 else { return }
            let length = max(selectionLength, 1)
            let ns = NSMutableString(string: text)
            ns.deleteCharacters(in: NSRange(location: cursor - length, length: length))
            text = ns as String
            cursor -= length
            selectionLength = 0
        case .endWord:
            insertText(
                endWordText, replacementRange: NSRange(location: NSNotFound, length: NSNotFound))
            calls.removeLast()
        case .ignore, .move, .step:
            break
        }
    }
}
