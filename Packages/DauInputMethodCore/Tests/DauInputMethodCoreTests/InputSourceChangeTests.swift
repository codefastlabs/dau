import Foundation
import Testing

@testable import DauInputMethodCore

@Suite("Input source change notifications (D4, any process can post them)")
struct InputSourceChangeTests {
    let own = "com.example.inputmethod.Dau"
    let dau = "com.example.inputmethod.Dau.vi"
    let us = "com.apple.keylayout.US"

    @Test("a notification with the same source still selected keeps the word")
    func spoofed() {
        #expect(!InputSourceChange.endsWord(previous: dau, current: dau, ownBundleID: own))
    }

    @Test("a real switch away ends the word, and so does the switch back")
    func realSwitch() {
        #expect(InputSourceChange.endsWord(previous: dau, current: us, ownBundleID: own))
        #expect(InputSourceChange.endsWord(previous: us, current: dau, ownBundleID: own))
    }

    @Test("when nothing can be told, the word ends")
    func unknown() {
        #expect(InputSourceChange.endsWord(previous: dau, current: nil, ownBundleID: own))
        #expect(InputSourceChange.endsWord(previous: nil, current: dau, ownBundleID: own))
        #expect(InputSourceChange.endsWord(previous: dau, current: dau, ownBundleID: nil))
    }

    @Test("Dấu is the bundle ID or one of its modes, not a lookalike prefix")
    func ownSource() {
        #expect(InputSourceChange.isOwn(dau, bundleID: own))
        #expect(InputSourceChange.isOwn(own, bundleID: own))
        #expect(!InputSourceChange.isOwn(own + "Other.vi", bundleID: own))
        #expect(!InputSourceChange.isOwn(us, bundleID: own))
        #expect(!InputSourceChange.isOwn(dau, bundleID: ""))
    }
}
