/// What the answers of a field may lack (D11 "App trả lời chậm"), told by the attributes it takes for
/// marked text, never by the name of its app (D5; docs/internal/research/InPlaceSupport.md, section 2).
public enum FieldAnswers: String, Sendable {
    /// Nothing: AppKit's own text view, which a text field edits in too, applies each key before the
    /// next one reaches the input method.
    case complete
    /// The keys the app runs itself, as ⌫ and Return: WebKit applies the text the input method inserts
    /// at once, while such a key may still wait in its queue. The text of a Mac Catalyst app, as
    /// Messages, is taken for the same.
    case lackKeys
    /// The latest edits: any other field, as a page of Chromium, which answers from a cache.
    case late

    /// `attributes`: `IMKTextInput.validAttributesForMarkedText`. Of the fields read or measured, only
    /// those of macOS itself take text alternatives, and macOS corrects words in no other; only
    /// AppKit's takes both a font and a language.
    public init(attributes: [String]) {
        if attributes.contains("NSFont"), attributes.contains("NSLanguage") {
            self = .complete
        } else if attributes.contains("NSTextAlternatives") {
            self = .lackKeys
        } else {
            self = .late
        }
    }
}
