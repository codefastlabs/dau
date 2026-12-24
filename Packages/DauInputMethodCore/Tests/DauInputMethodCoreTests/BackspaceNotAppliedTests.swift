import Foundation
import Testing

@testable import DauInputMethodCore

/// N3 "Ngoại lệ sau ⌫ chưa áp" in Safari with a busy page: the ⌫ waits in WebKit's key
/// queue while the input method's calls reach the page at once. The first ask is answered
/// once the page is free, still before the ⌫; the page applies the ⌫ a few ms later
/// (`docs/internal/Architecture.md`, "App trả lời chậm").
@Suite("In-place mode: the key after a ⌫ the page has not applied yet (Safari)")
struct BackspaceNotAppliedTests {
    @Test("khoong⌫g: the g waits until the page shows the ⌫, then is typed at the caret")
    func letterWaits() {
        var s = MoveKeyTests.Session()
        s.client.answers = [NSRange(location: 0, length: 0)]
        s.type("kho", after: 0.04)
        s.client.text = "kho"
        s.client.answers = [NSRange(location: 3, length: 0)]
        s.type("ong", after: 0.04)
        s.key(.backspace, after: 0.04)
        s.client.text = "khôn"
        s.client.answers = [
            NSRange(location: 5, length: 0), NSRange(location: 5, length: 0),
            NSRange(location: 4, length: 0),
        ]
        s.type("g", after: 0.04)
        #expect(s.last.backspaceWait?.applied == true)
        #expect(s.last.backspaceWait?.asks == 2)
        #expect(s.client.inserts.last?.text == "g")
        #expect(s.client.inserts.last?.range.location == NSNotFound)
    }

    /// 51 ms is past `InPlaceComposer.settleInterval`, a person's pace; a page busy 300 ms of
    /// every second (D13, level 2) can still hold the ⌫ 290 ms later.
    @Test(
        "Hoc ⌫j with j at a person's pace after the ⌫: it waits for the ⌫, then marks the word — Học",
        arguments: [0.051, 0.29])
    func markKeyWaits(pace: TimeInterval) {
        var s = MoveKeyTests.Session()
        s.client.answers = [NSRange(location: 0, length: 0)]
        s.type("Hoc ", after: 0.04)
        s.key(.backspace, after: 0.04)
        s.client.text = "Hoc"
        s.client.answers = [NSRange(location: 4, length: 0), NSRange(location: 3, length: 0)]
        s.type("j", after: pace)
        #expect(s.last.backspaceWait?.applied == true)
        #expect(s.client.inserts.last?.text == "ọc")
        #expect(s.client.inserts.last?.range == NSRange(location: 1, length: 2))
    }
}
