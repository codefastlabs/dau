import AppKit
import SwiftUI

/// The "Keys typed" field of the problem report: an AppKit text field, so its editing can
/// allow English input sources only (`EnglishOnlyTextField`).
struct KeysTextField: NSViewRepresentable {
    @Binding var text: String
    let prompt: String
    let accessibilityLabel: String

    /// Lets a script focus the field through the Accessibility API.
    static let accessibilityIdentifier = "reportKeysField"

    func makeNSView(context: Context) -> NSTextField {
        let field = EnglishOnlyTextField()
        field.isEditable = true
        field.isSelectable = true
        field.isBezeled = true
        field.bezelStyle = .roundedBezel
        field.usesSingleLineMode = true
        field.cell?.isScrollable = true
        field.cell?.wraps = false
        field.lineBreakMode = .byClipping
        field.font = .monospacedSystemFont(ofSize: NSFont.systemFontSize, weight: .regular)
        field.placeholderString = prompt
        field.setAccessibilityLabel(accessibilityLabel)
        field.setAccessibilityIdentifier(Self.accessibilityIdentifier)
        field.delegate = context.coordinator
        field.setContentHuggingPriority(.defaultLow, for: .horizontal)
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return field
    }

    func updateNSView(_ field: NSTextField, context: Context) {
        context.coordinator.text = $text
        if field.stringValue != text { field.stringValue = text }
    }

    func makeCoordinator() -> Coordinator { Coordinator(text: $text) }

    final class Coordinator: NSObject, NSTextFieldDelegate {
        var text: Binding<String>
        init(text: Binding<String>) { self.text = text }

        func controlTextDidChange(_ notification: Notification) {
            guard let field = notification.object as? NSTextField else { return }
            text.wrappedValue = field.stringValue
        }
    }
}

/// A text field that allows English input sources only while it edits, so the report gets
/// the keys as typed, not what Dấu (`TISIntendedLanguage` vi) made of them. The field editor
/// is shared by the window's fields, so `releaseInputSource` lifts the restriction. macOS
/// selects the user's source again only when another input context takes over, not when the
/// window closes or the app quits, so the field selects it itself.
final class EnglishOnlyTextField: NSTextField {
    /// The context restricted while this field edits, and the source it had before.
    private weak var restrictedContext: NSTextInputContext?
    private var userSource: NSTextInputSourceIdentifier?

    override func becomeFirstResponder() -> Bool {
        guard super.becomeFirstResponder() else { return false }
        if let context = currentEditor()?.inputContext {
            userSource = context.selectedKeyboardInputSource
            context.allowedInputSourceLocales = ["en"]
            restrictedContext = context
        }
        return true
    }

    override func textDidEndEditing(_ notification: Notification) {
        releaseInputSource()
        super.textDidEndEditing(notification)
    }

    /// Lifts the restriction and selects the source the user had before the field; call
    /// while the field still edits (`ReportWindowController` on close and quit).
    func releaseInputSource() {
        guard let context = restrictedContext else { return }
        context.allowedInputSourceLocales = nil
        if let userSource { context.selectedKeyboardInputSource = userSource }
        restrictedContext = nil
        userSource = nil
    }
}
