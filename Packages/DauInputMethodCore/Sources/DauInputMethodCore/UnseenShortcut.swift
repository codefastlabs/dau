import AppKit

/// Tells when a shortcut with ⌘, ⌃ or ⌥ went to the app without reaching the input method (D11 "Sau
/// phím tắt"), as a menu key equivalent of TextEdit (⌘A) or ⌃W in Terminal does. The input method
/// then sees only the modifier go down and up (`flagsChanged`).
///
/// Only a key or click that carries the modifier tells that the shortcut reached the input method.
public struct UnseenShortcut: Equatable {
    private static let modifiers: NSEvent.ModifierFlags = [.command, .control, .option]

    private var held: NSEvent.ModifierFlags = []
    /// Modifiers that a key or click carried to the input method since they last went up.
    private var seen: NSEvent.ModifierFlags = []
    /// One of the modifiers pressed together went up without being `seen`.
    private var missedOne = false

    public init() {}

    /// The modifiers changed to `flags`. True when ⌘, ⌃ and ⌥ are all up again and one of them was
    /// down with no key or click carrying it reaching the input method: the app may have run a
    /// shortcut.
    public mutating func modifiersChanged(_ flags: NSEvent.ModifierFlags) -> Bool {
        let down = flags.intersection(Self.modifiers)
        let released = held.subtracting(down)
        if !released.isSubset(of: seen) { missedOne = true }
        seen.subtract(released)
        held = down
        guard down.isEmpty, missedOne else { return false }
        missedOne = false
        return true
    }

    /// Which of ⌘, ⌃ and ⌥ go down with this change to `flags`; ask before `modifiersChanged`.
    public func goingDown(_ flags: NSEvent.ModifierFlags) -> NSEvent.ModifierFlags {
        flags.intersection(Self.modifiers).subtracting(held)
    }

    /// A key or a click with `modifiers` reached the input method, which handles it itself.
    public mutating func noteEvent(modifiers: NSEvent.ModifierFlags) {
        seen.formUnion(modifiers.intersection(Self.modifiers))
    }

    /// The controller was activated or deactivated: a modifier held across it belongs to another
    /// app.
    public mutating func reset() {
        self = UnseenShortcut()
    }
}
