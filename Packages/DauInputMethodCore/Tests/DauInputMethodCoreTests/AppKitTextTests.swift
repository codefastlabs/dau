import AppKit
import Testing

@testable import DauInputMethodCore

@Suite("AppKitText: AppKit's own text view told by what it declares")
struct AppKitTextTests {
    @Test("a text view, rich or plain, and the editor of a text field")
    @MainActor
    func textViews() throws {
        let plain = NSTextView()
        plain.isRichText = false
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 100, height: 40), styleMask: [],
            backing: .buffered,
            defer: true)
        let editor = try #require(window.fieldEditor(true, for: NSTextField()) as? NSTextView)
        for view in [NSTextView(), plain, editor] {
            #expect(
                AppKitText.isDeclared(by: view.validAttributesForMarkedText().map(\.rawValue)))
        }
    }

    /// Lists of InPlaceSupport.md, section 2, then a font with no language and an empty list.
    @Test(
        "web pages and apps that draw their own text",
        arguments: [
            ["NSUnderline", "NSUnderlineColor", "NSMarkedClauseSegment"],
            [
                "NSUnderline", "NSUnderlineColor", "NSMarkedClauseSegment",
                "NSTextInputReplacementRangeAttributeName",
            ],
            [
                "NSUnderline", "NSUnderlineColor", "NSMarkedClauseSegment", "NSTextAlternatives",
                "NSTextInsertionUndoable", "NSBackgroundColor", "NSColor",
            ],
            ["NSUnderline", "NSUnderlineColor", "NSColor", "NSBackgroundColor"],
            ["NSUnderline"], ["NSFont", "NSUnderline"], [],
        ])
    func others(_ attributes: [String]) {
        #expect(!AppKitText.isDeclared(by: attributes))
    }
}
