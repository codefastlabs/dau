import AppKit

/// Tells when a ⌘ shortcut went to the app without reaching the input method (D11 "Sau phím
/// tắt"). An AppKit app runs a menu key equivalent (⌘A, ⌘Z in TextEdit) before the input
/// method sees the key; the input method sees only ⌘ go down and up (`flagsChanged`).
public struct UnseenShortcut: Equatable {
    private var commandDown = false
    private var eventSinceCommandDown = false

    public init() {}

    /// The modifiers changed to `flags`. True when ⌘ went up with no key or click reaching
    /// the input method since it went down: the app may have run a shortcut.
    public mutating func modifiersChanged(_ flags: NSEvent.ModifierFlags) -> Bool {
        let down = flags.contains(.command)
        defer { commandDown = down }
        if down, !commandDown { eventSinceCommandDown = false }
        return !down && commandDown && !eventSinceCommandDown
    }

    /// A key or a click reached the input method, which handles it itself.
    public mutating func noteEvent() {
        eventSinceCommandDown = true
    }

    /// The controller was activated or deactivated: a ⌘ held across it belongs to another app.
    public mutating func reset() {
        self = UnseenShortcut()
    }
}
