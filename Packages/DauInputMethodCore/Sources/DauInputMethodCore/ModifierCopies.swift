import AppKit

/// Tells the modifier changes a client sends again from those of the keyboard, and when a ⌘
/// shortcut the input method saw has reached the app (D11 "Bản sao phím bổ trợ";
/// `docs/internal/research/ChromeShortcutOrder.md` sections 1.3 and 4).
///
/// A copy repeats the key and modifiers of a keyboard change not copied yet. Before the client
/// has shown that it sends copies, only a copy no keyboard could have sent counts.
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
        var keyCode: UInt16
        var flags: NSEvent.ModifierFlags
        var time: TimeInterval
    }

    /// How long typed characters wait for the copy after a shortcut key: longer than a page
    /// busy most of every second takes to return it.
    public static let shortcutWait: TimeInterval = 1.5
    /// A keyboard change older than this is taken to have lost its copy.
    static let copyAge: TimeInterval = 3
    /// How long after the keyboard's last change a change against the keyboard's state shows
    /// that the client sends copies: the keyboard state lags synthetic keys sent a few
    /// milliseconds apart.
    static let provingAge: TimeInterval = 0.15
    static let tracked: NSEvent.ModifierFlags = [.command, .shift, .option, .control]
    static let commandKeys: Set<UInt16> = [0x36, 0x37]

    /// The modifiers held after the keyboard's last change.
    private var keyboard: NSEvent.ModifierFlags = []
    /// Keyboard changes whose copy has not come, oldest first.
    private var notCopied: [KeyboardChange] = []
    private var nextNumber: UInt64 = 0
    private var lastKeyboardTime: TimeInterval = -.infinity
    /// Changes numbered from here came after the shortcut key waited for.
    private var waitFrom: UInt64?
    /// The client has sent a copy.
    public private(set) var sendsCopies = false
    /// A wait ran out: the client must send the copy of a ⌘ change before keys are held again.
    private var needsCommandCopy = false

    public init() {}

    public var waitsForShortcut: Bool { waitFrom != nil }

    /// The modifiers changed to `flags` by key `keyCode` at `time` (seconds), while the keyboard
    /// holds `held` (HID system state).
    public mutating func changed(to flags: NSEvent.ModifierFlags, keyCode: UInt16,
                                 keyboardHolds held: NSEvent.ModifierFlags, at time: TimeInterval) -> Change {
        let flags = flags.intersection(Self.tracked)
        notCopied.removeAll { time - $0.time > Self.copyAge }
        guard let index = copiedIndex(flags: flags, keyCode: keyCode, held: held.intersection(Self.tracked), at: time)
        else {
            noteKeyboardChange(flags, keyCode: keyCode, at: time)
            return .keyboard
        }
        let original = notCopied[index]
        notCopied.removeFirst(index + 1)
        sendsCopies = true
        if Self.commandKeys.contains(keyCode) { needsCommandCopy = false }
        guard let waitFrom, original.number >= waitFrom, !flags.contains(.command) else { return .copy }
        self.waitFrom = nil
        return .copyAfterShortcut
    }

    /// A ⌘ shortcut key reached the input method. True when keys typed next wait for the copy
    /// of the next ⌘ release, which tells that the app ran the shortcut.
    public mutating func shortcutKey() -> Bool {
        guard sendsCopies, !needsCommandCopy else { return false }
        waitFrom = nextNumber
        return true
    }

    /// The copy did not come in `shortcutWait`.
    public mutating func waitRanOut() {
        waitFrom = nil
        needsCommandCopy = true
    }

    /// The hold ended before the copy came.
    public mutating func stopWaiting() {
        waitFrom = nil
    }

    /// The controller was deactivated: copies still to come belong to the session that ended.
    public mutating func deactivate() {
        notCopied = []
        waitFrom = nil
        keyboard = []
    }

    /// Index in `notCopied` of the keyboard change this change copies, nil for a keyboard change.
    /// A copy that changes the modifiers disagrees with what the keyboard holds. Before the client
    /// has sent a copy, a copy must be one no keyboard sends: one that leaves the modifiers as
    /// they are repeats the keyboard's latest change (releasing one ⇧ while the other is held
    /// repeats an earlier one), and one that changes them comes long enough after the keyboard's
    /// latest change that the keyboard state cannot be lagging.
    private func copiedIndex(flags: NSEvent.ModifierFlags, keyCode: UInt16, held: NSEvent.ModifierFlags,
                             at time: TimeInterval) -> Int? {
        guard let index = notCopied.firstIndex(where: { $0.keyCode == keyCode && $0.flags == flags }) else {
            return nil
        }
        if sendsCopies { return flags == keyboard || flags != held ? index : nil }
        if flags == keyboard { return notCopied[index].number &+ 1 == nextNumber ? index : nil }
        return flags != held && time - lastKeyboardTime >= Self.provingAge ? index : nil
    }

    private mutating func noteKeyboardChange(_ flags: NSEvent.ModifierFlags, keyCode: UInt16, at time: TimeInterval) {
        keyboard = flags
        lastKeyboardTime = time
        notCopied.append(KeyboardChange(number: nextNumber, keyCode: keyCode, flags: flags, time: time))
        nextNumber &+= 1
    }
}
