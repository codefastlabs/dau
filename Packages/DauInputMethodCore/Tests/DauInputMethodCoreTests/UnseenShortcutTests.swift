import AppKit
@testable import DauInputMethodCore
import Testing

@Suite("UnseenShortcut: a ⌘ shortcut the app ran without the input method seeing the key (D11)")
struct UnseenShortcutTests {
    @Test("⌘ down then up with no key in between: a shortcut may have run")
    func commandWithNoKey() {
        var watch = Watch()
        let ran1 = watch.changed(.command)
        #expect(!ran1)
        let ran2 = watch.changed([])
        #expect(ran2)
    }

    @Test("⌘ down, a ⌘ key the input method sees, ⌘ up: nothing more to do")
    func commandWithSeenKey() {
        var watch = Watch()
        _ = watch.changed(.command)
        watch.noteEvent(modifiers: .command)
        let ran3 = watch.changed([])
        #expect(!ran3)
    }

    @Test("a key or click without ⌘ does not count, before ⌘ goes down or after the last ⌘ up")
    func eventWithoutCommand() {
        var watch = Watch()
        watch.noteEvent(modifiers: [])
        watch.noteEvent(modifiers: .shift)
        _ = watch.changed(.command)
        let ran4 = watch.changed([])
        #expect(ran4)
    }

    @Test("Chrome order: the ⌘ key arrives before ⌘ goes down, and the next keys before ⌘ goes up")
    func lateModifierEvents() {
        var watch = Watch()
        watch.noteEvent(modifiers: .command)
        _ = watch.changed(.command)
        let first = watch.changed([])
        #expect(!first)
        watch.noteEvent(modifiers: [.command, .shift])
        watch.noteEvent(modifiers: [])
        _ = watch.changed([.command, .shift])
        let second = watch.changed([])
        #expect(!second)
    }

    @Test("a seen ⌘ key counts for one ⌘ up only")
    func seenKeyCountsOnce() {
        var watch = Watch()
        _ = watch.changed(.command)
        watch.noteEvent(modifiers: .command)
        watch.noteEvent(modifiers: .command)
        _ = watch.changed([])
        _ = watch.changed(.command)
        let next = watch.changed([])
        #expect(next)
    }

    @Test("⇧ alone never counts, and ⇧ going up while ⌘ stays down does not end the shortcut")
    func otherModifiers() {
        var watch = Watch()
        let ran5 = watch.changed(.shift)
        #expect(!ran5)
        let ran6 = watch.changed([])
        #expect(!ran6)
        let ran7 = watch.changed([.command, .shift])
        #expect(!ran7)
        let ran8 = watch.changed(.command)
        #expect(!ran8)
        let ran9 = watch.changed([])
        #expect(ran9)
    }

    @Test("⌘ held across an activation belongs to the other app")
    func resetForgetsHeldCommand() {
        var watch = Watch()
        _ = watch.changed(.command)
        watch.reset()
        let ran10 = watch.changed([])
        #expect(!ran10)
    }

    @Test("Chrome sends the modifier events of a seen ⌘⇧Z again after the next key: the copies are skipped")
    func replayedModifierEvents() {
        var watch = UnseenShortcut()
        let sequence: [(NSEvent.ModifierFlags, TimeInterval)] = [(.command, 1.0), ([.command, .shift], 1.01),
                                                                 (.command, 1.02), ([], 1.03)]
        for (flags, time) in sequence.prefix(2) { _ = watch.modifiersChanged(flags, at: time) }
        watch.noteEvent(modifiers: [.command, .shift])
        var asked = false
        for (flags, time) in sequence.suffix(2) { asked = asked || watch.modifiersChanged(flags, at: time) }
        #expect(!asked)
        for (flags, time) in sequence { asked = asked || watch.modifiersChanged(flags, at: time) }
        #expect(!asked)
    }
}

/// `UnseenShortcut` fed modifier events one millisecond apart, in order.
private struct Watch {
    var shortcut = UnseenShortcut()
    var time: TimeInterval = 0
    mutating func changed(_ flags: NSEvent.ModifierFlags) -> Bool {
        time += 0.001
        return shortcut.modifiersChanged(flags, at: time)
    }
    mutating func noteEvent(modifiers: NSEvent.ModifierFlags) { shortcut.noteEvent(modifiers: modifiers) }
    mutating func reset() { shortcut.reset() }
}
