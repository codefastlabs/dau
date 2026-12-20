import AppKit

/// Tells the modifier changes a client sends again from those of the keyboard, and when a ⌘
/// shortcut the input method saw has reached the app (D11 "Sau phím tắt").
///
/// Chrome hands every key to the page and runs a ⌘ shortcut the page does not bind (⌘A, ⌘Z) only
/// when the page returns the key, while text the input method inserts reaches the page at once.
/// A modifier change the page returns reaches the input method a second time, in the order the
/// keyboard sent them, so the copy of the ⌘ release after a shortcut key comes once the app has
/// sent the shortcut's command to the page (`docs/internal/research/ChromeShortcutOrder.md`).
public struct ModifierCopies: Equatable {
    /// What a modifier change is.
    public enum Change: Equatable {
        /// The keyboard changed the modifiers.
        case keyboard
        /// A copy of an earlier keyboard change.
        case copy
        /// The copy of the ⌘ release after the shortcut key `shortcutKey()` waits for.
        case copyAfterShortcut
    }

    private struct KeyboardChange: Equatable {
        var number: UInt64
        var flags: NSEvent.ModifierFlags
    }

    /// How long typed characters wait for the copy after a shortcut key: longer than a page
    /// busy most of every second takes to return it (`ChromeShortcutOrder.md`).
    public static let shortcutWait: TimeInterval = 1.5

    static let tracked: NSEvent.ModifierFlags = [.command, .shift, .option, .control]
    /// Keyboard changes remembered for their copies; a client that sends none keeps the last ones.
    static let rememberedChanges = 32

    /// The modifiers held after the keyboard's last change.
    private var keyboard: NSEvent.ModifierFlags = []
    /// Keyboard changes whose copy has not come, oldest first.
    private var notCopied: [KeyboardChange] = []
    private var nextNumber: UInt64 = 0
    /// Changes numbered from here came after the shortcut key waited for.
    private var waitFrom: UInt64?
    /// The client sent a copy since this value was made.
    public private(set) var sendsCopies = false

    public init() {}

    public var waitsForShortcut: Bool { waitFrom != nil }

    /// The modifiers changed to `flags` while the keyboard holds `held` (HID system state).
    /// A change to what the keyboard holds is the keyboard's; a change that repeats the oldest
    /// keyboard change not copied yet is its copy.
    public mutating func changed(to flags: NSEvent.ModifierFlags, keyboardHolds held: NSEvent.ModifierFlags) -> Change {
        let flags = flags.intersection(Self.tracked)
        let isKeyboardChange = flags != keyboard && flags == held.intersection(Self.tracked)
        guard !isKeyboardChange, let oldest = notCopied.first, oldest.flags == flags else {
            noteKeyboardChange(flags)
            return .keyboard
        }
        notCopied.removeFirst()
        sendsCopies = true
        guard let waitFrom, oldest.number >= waitFrom, !flags.contains(.command) else { return .copy }
        self.waitFrom = nil
        return .copyAfterShortcut
    }

    /// A ⌘ shortcut key reached the input method. True when the client sends copies: the
    /// copy of the next ⌘ release tells that the app ran the shortcut.
    public mutating func shortcutKey() -> Bool {
        guard sendsCopies else { return false }
        waitFrom = nextNumber
        return true
    }

    /// Stop waiting for the shortcut (the wait ran out).
    public mutating func stopWaiting() {
        waitFrom = nil
    }

    private mutating func noteKeyboardChange(_ flags: NSEvent.ModifierFlags) {
        keyboard = flags
        notCopied.append(KeyboardChange(number: nextNumber, flags: flags))
        nextNumber &+= 1
        if notCopied.count > Self.rememberedChanges { notCopied.removeFirst() }
    }
}
