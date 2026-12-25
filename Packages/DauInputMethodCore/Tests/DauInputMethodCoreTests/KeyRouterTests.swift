import AppKit
import Testing

@testable import DauInputMethodCore

@Suite("KeyRouter")
struct KeyRouterTests {
    private func route(
        _ keyCode: UInt16, _ characters: String?, _ modifiers: NSEvent.ModifierFlags = []
    ) -> KeyRoute {
        KeyRouter.route(keyCode: keyCode, modifiers: modifiers, characters: characters)
    }

    @Test("a ⌘ shortcut may move the focus, but for the standard ones of the text at the caret")
    func focusEffect() {
        func effect(_ key: String?, _ modifiers: NSEvent.ModifierFlags) -> KeyRouter.FocusEffect {
            KeyRouter.focusEffect(modifiers: modifiers, key: key)
        }
        for key in ["l", "k", "f", "p", "t", "1", "`"] {
            #expect(effect(key, .command) == .mayLeaveField)
        }
        for key in ["a", "c", "s", "S"] {
            #expect(effect(key, [.command, .capsLock]) == .changesNoText)
        }
        for key in ["z", "x", "v"] { #expect(effect(key, .command) == .other) }
        #expect(effect("Z", [.command, .shift]) == .other)
        #expect(effect("S", [.command, .shift]) == .mayLeaveField)
        #expect(effect(nil, .command) == .mayLeaveField)
        #expect(effect("l", .control) == .other && effect("l", []) == .other)
    }

    @Test("letters, digits, space and punctuation go to the engine")
    func characters() {
        #expect(route(0x00, "a") == .character("a"))
        #expect(route(0x00, "A", .shift) == .character("A"))
        #expect(route(0x00, "A", .capsLock) == .character("A"))
        #expect(route(0x12, "1") == .character("1"))
        #expect(route(0x31, " ") == .character(" "))
        #expect(route(0x2B, ",") == .character(","))
        #expect(route(0x21, "[") == .character("["))
    }

    @Test("⌘, ⌃, ⌥ shortcuts only reset (D4)")
    func shortcuts() {
        #expect(route(0x00, "a", .command) == .ignore)
        #expect(route(0x00, "a", .control) == .ignore)
        #expect(route(0x0E, "´", .option) == .ignore)
        #expect(route(0x33, "\u{7F}", .option) == .ignore)
        #expect(route(0x24, "\r", .command) == .ignore)
    }

    @Test("Delete goes to backspace, never to handle as 0x7F")
    func backspace() {
        #expect(route(0x33, "\u{7F}") == .backspace)
        #expect(route(0x33, "\u{7F}", .shift) == .backspace)
    }

    @Test("what a terminal sends for a key, only when no modifier is down")
    func terminalText() {
        let texts: [(key: UInt16, text: String?)] = [
            (0x24, "\r"), (0x4C, "\r"), (0x30, "\t"), (0x35, "\u{1B}"),
            (0x7E, "\u{1B}[A"), (0x7D, "\u{1B}[B"), (0x7C, "\u{1B}OC"), (0x7B, "\u{1B}OD"),
            // ⌫, ⌦, Home and a letter.
            (0x33, nil), (0x75, nil), (0x73, nil), (0x00, nil),
        ]
        for (key, text) in texts {
            #expect(
                KeyRouter.terminalText(keyCode: key, modifiers: [.numericPad, .function]) == text)
            for modifier in [NSEvent.ModifierFlags.shift, .control, .option, .command] {
                #expect(KeyRouter.terminalText(keyCode: key, modifiers: modifier) == nil)
            }
        }
    }

    @Test("Return, Tab and keypad Enter end the word and stay with the app")
    func endWord() {
        #expect(route(0x24, "\r") == .endWord)
        #expect(route(0x24, "\r", .shift) == .endWord)
        #expect(route(0x30, "\t") == .endWord)
        #expect(route(0x30, "\u{19}", .shift) == .endWord)
        #expect(route(0x4C, "\u{03}") == .endWord)
    }

    @Test(
        "arrows, Esc, navigation and function keys only reset (D4); those that move the caret say so, and a plain ← or → says by how much"
    )
    func navigation() {
        #expect(route(0x7B, "\u{F702}", [.function, .numericPad]) == .step(-1))
        #expect(route(0x7C, "\u{F703}", [.function, .numericPad]) == .step(1))
        #expect(route(0x7B, "\u{F702}", [.function, .numericPad, .capsLock]) == .step(-1))
        #expect(route(0x7B, "\u{F702}", [.shift, .function, .numericPad]) == .move)
        #expect(route(0x7C, "\u{F703}", [.option, .function, .numericPad]) == .move)
        #expect(route(0x7E, "\u{F700}", [.function, .numericPad]) == .move)
        #expect(route(0x7B, "\u{F702}", [.function, .numericPad]).movesCaret)
        #expect(route(0x7E, "\u{F700}", [.function, .numericPad]).movesCaret)
        #expect(!route(0x35, "\u{1B}").movesCaret)
        #expect(route(0x35, "\u{1B}") == .ignore)
        #expect(route(0x75, "\u{F728}", .function) == .ignore)
        #expect(route(0x73, "\u{F729}", .function) == .move)
        // F5 has no dedicated route: its private-use character resets.
        #expect(route(0x60, "\u{F708}", .function) == .ignore)
    }

    @Test("dead keys, empty or multi-character events never reach the engine (D18)")
    func malformed() {
        #expect(route(0x00, nil) == .ignore)
        #expect(route(0x00, "") == .ignore)
        #expect(route(0x00, "ab") == .ignore)
        #expect(route(0x00, "\u{0}") == .ignore)
        #expect(route(0xFFFF, "a") == .character("a"))
    }

    @Test("an emoji is one scalar and goes to the engine as a word-ending character")
    func emoji() {
        #expect(route(0x00, "😀") == .character("😀"))
    }
}
