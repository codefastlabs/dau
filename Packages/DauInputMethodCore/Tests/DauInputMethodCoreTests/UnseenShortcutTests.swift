import AppKit
import Testing

@testable import DauInputMethodCore

@Suite("UnseenShortcut: a shortcut the app ran without the input method seeing the key (D11)")
struct UnseenShortcutTests {
    /// `modifiersChanged` for each change in turn.
    private func changes(
        _ watch: inout UnseenShortcut, _ flags: NSEvent.ModifierFlags...
    ) -> [Bool] {
        flags.map { watch.modifiersChanged($0) }
    }

    @Test("down then up with no key in between: a shortcut may have run")
    func noKey() {
        for modifier in [NSEvent.ModifierFlags.command, .control, .option] {
            var watch = UnseenShortcut()
            #expect(changes(&watch, modifier, []) == [false, true])
        }
    }

    @Test("a key the input method sees with the modifier down: nothing more to do")
    func seenKey() {
        for modifier in [NSEvent.ModifierFlags.command, .control, .option] {
            var watch = UnseenShortcut()
            _ = watch.modifiersChanged(modifier)
            watch.noteEvent(modifiers: modifier)
            let ran = watch.modifiersChanged([])
            #expect(!ran)
        }
    }

    @Test("a key or click without ⌘ does not count, before ⌘ goes down or after the last ⌘ up")
    func eventWithoutCommand() {
        var watch = UnseenShortcut()
        watch.noteEvent(modifiers: [])
        watch.noteEvent(modifiers: .shift)
        watch.noteEvent(modifiers: .control)
        #expect(changes(&watch, .command, []) == [false, true])
    }

    @Test("Chrome order: the ⌘ key arrives before ⌘ goes down, and the next keys before ⌘ goes up")
    func lateModifierEvents() {
        var watch = UnseenShortcut()
        watch.noteEvent(modifiers: .command)
        #expect(changes(&watch, .command, []) == [false, false])
        watch.noteEvent(modifiers: [.command, .shift])
        watch.noteEvent(modifiers: [])
        #expect(changes(&watch, [.command, .shift], []) == [false, false])
    }

    @Test("a seen ⌘ key counts for one ⌘ up only")
    func seenKeyCountsOnce() {
        var watch = UnseenShortcut()
        _ = watch.modifiersChanged(.command)
        watch.noteEvent(modifiers: .command)
        watch.noteEvent(modifiers: .command)
        #expect(changes(&watch, [], .command, []) == [false, false, true])
    }

    @Test("⇧ alone never counts, and ⇧ going up while ⌘ stays down does not end the shortcut")
    func shift() {
        var watch = UnseenShortcut()
        #expect(changes(&watch, .shift, []) == [false, false])
        #expect(
            changes(&watch, [.command, .shift], .command, []) == [false, false, true])
    }

    @Test("modifiers held together are asked about once, when the last goes up")
    func heldTogether() {
        var watch = UnseenShortcut()
        #expect(
            changes(&watch, .control, [.control, .option], .option, [], .shift, [])
                == [false, false, false, true, false, false])
    }

    @Test("a key seen with ⌘ does not hide a ⌃ shortcut of the same press")
    func seenWithAnotherModifier() {
        var watch = UnseenShortcut()
        _ = watch.modifiersChanged(.command)
        watch.noteEvent(modifiers: .command)
        #expect(changes(&watch, [.command, .control], .command, []) == [false, false, true])
    }

    @Test("a modifier goes down once per press, whatever others do meanwhile")
    func goingDown() {
        var watch = UnseenShortcut()
        #expect(watch.goingDown(.shift) == [])
        #expect(watch.goingDown([.control, .shift]) == .control)
        _ = watch.modifiersChanged(.control)
        #expect(watch.goingDown([.control, .shift]) == [])
        #expect(watch.goingDown([.control, .option]) == .option)
        _ = watch.modifiersChanged([])
        #expect(watch.goingDown([.control, .command]) == [.control, .command])
    }

    @Test("⌘ held across an activation belongs to the other app")
    func resetForgetsHeldCommand() {
        var watch = UnseenShortcut()
        _ = watch.modifiersChanged(.command)
        watch.reset()
        let ran = watch.modifiersChanged([])
        #expect(!ran)
    }
}
