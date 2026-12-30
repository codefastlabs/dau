import Testing

@testable import DauInputMethodCore

/// Chrome hands no click to an input method (D11 "Cú bấm không báo"). `FakeDocument` answers as its pages do
/// at rest; `isAppKitText` and `isWebKitPage` make it a field that tells of every click in its text.
@Suite("UnseenClick: a click no client told of")
struct UnseenClickTests {
    @Test("only clicks not told since the last key count")
    func counts() {
        var watch = UnseenClick()
        #expect([5, 5, 6, 6].map { watch.keyDown(clicks: $0) } == [false, false, true, false])
        watch.clickTold(clicks: 7)
        #expect([7, 9, 9].map { watch.keyDown(clicks: $0) } == [false, true, false])
        watch.clickTold(clicks: .max)
        #expect([0, 0].map { watch.keyDown(clicks: $0) } == [true, false])  // the count wraps
    }

    @Test(
        "a click back into the sentence: the mark goes on the word there",
        arguments: [
            ("Cacs con chuc mej vui", "Các con chuc", "s", "Các con chúc mẹ vui"),
            ("Hoom nay me vui", "Hôm nay me", "j", "Hôm nay mẹ vui"),
            ("Mej mua quan cho bes", "Mẹ mua quan", "⌫f", "Mẹ mua quà cho bé"),
        ])
    func clickBack(_ typed: String, _ before: String, _ keys: String, _ expected: String) {
        var s = InPlaceSession()
        s.type(typed)
        s.doc.cursor = before.utf16.count
        s.composer.clickedUnseen(engine: &s.engine, client: s.doc)
        s.type(keys)
        #expect(s.doc.text == expected)
        #expect(s.overCalls == 0)
    }

    @Test(
        "where every click in the text is told, one on a menu leaves the word as it is",
        arguments: [true, false])
    func clickOnMenu(_ isAppKit: Bool) {
        var s = InPlaceSession()
        (s.doc.isAppKitText, s.doc.isWebKitPage) = (isAppKit, !isAppKit)
        s.type("ddepq")
        s.composer.clickedUnseen(engine: &s.engine, client: s.doc)
        s.type(" ")
        #expect(s.doc.text == "ddepq ")  // the word is still known by its keys (D4)
    }
}
