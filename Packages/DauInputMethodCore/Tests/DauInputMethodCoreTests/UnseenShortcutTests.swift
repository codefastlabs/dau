import AppKit
@testable import DauInputMethodCore
import Testing

@Suite("UnseenShortcut: a ⌘ shortcut the app ran without the input method seeing the key (D11)")
struct UnseenShortcutTests {
    @Test("⌘ down then up with no key in between: a shortcut may have run")
    func commandWithNoKey() {
        var watch = UnseenShortcut()
        let ran1 = watch.modifiersChanged(.command)
        #expect(!ran1)
        let ran2 = watch.modifiersChanged([])
        #expect(ran2)
    }

    @Test("⌘ down, a key the input method sees, ⌘ up: nothing more to do")
    func commandWithSeenKey() {
        var watch = UnseenShortcut()
        _ = watch.modifiersChanged(.command)
        watch.noteEvent()
        let ran3 = watch.modifiersChanged([])
        #expect(!ran3)
    }

    @Test("a key before ⌘ goes down does not count for that ⌘")
    func keyBeforeCommand() {
        var watch = UnseenShortcut()
        watch.noteEvent()
        _ = watch.modifiersChanged(.command)
        let ran4 = watch.modifiersChanged([])
        #expect(ran4)
    }

    @Test("⇧ alone never counts, and ⇧ going up while ⌘ stays down does not end the shortcut")
    func otherModifiers() {
        var watch = UnseenShortcut()
        let ran5 = watch.modifiersChanged(.shift)
        #expect(!ran5)
        let ran6 = watch.modifiersChanged([])
        #expect(!ran6)
        let ran7 = watch.modifiersChanged([.command, .shift])
        #expect(!ran7)
        let ran8 = watch.modifiersChanged(.command)
        #expect(!ran8)
        let ran9 = watch.modifiersChanged([])
        #expect(ran9)
    }

    @Test("⌘ held across an activation belongs to the other app")
    func resetForgetsHeldCommand() {
        var watch = UnseenShortcut()
        _ = watch.modifiersChanged(.command)
        watch.reset()
        let ran10 = watch.modifiersChanged([])
        #expect(!ran10)
    }
}
