/// Tells AppKit's own text view from every other field by what the field declares, never by the name
/// of its app (D5): the attributes it takes for marked text
/// (docs/internal/research/InPlaceSupport.md, section 2).
public enum AppKitText {
    /// Whether these attributes (`IMKTextInput.validAttributesForMarkedText`) are those of
    /// `NSTextView`, which a text field edits in too. Of the fields read or measured, no other one
    /// takes both a font and a language.
    public static func isDeclared(by attributes: [String]) -> Bool {
        attributes.contains("NSFont") && attributes.contains("NSLanguage")
    }
}
