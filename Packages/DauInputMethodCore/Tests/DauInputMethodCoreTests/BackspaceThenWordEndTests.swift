import DauEngine
import Testing

@testable import DauInputMethodCore

/// D32 × D4: the end of a word a ⌫ went into, and what the app shows of that ⌫
/// (D11 "⌫ chưa được xác nhận").
@Suite("In-place mode: the end of a word with a ⌫ in it")
struct BackspaceThenWordEndTests {
    @Test(
        "a slip deleted: the word ends as its keys",
        arguments: [
            ("withq⌫ ", "with "), ("deepp⌫, ", "deep, "), ("serverr⌫⏎", "server\n"),
            ("windoes⌫⌫ws ", "windows "), ("goossens ⌫⌫sx⌫ ", "goossens "),
            ("woq⌫rk ", "work "), ("muafn⌫ ", "mùa "), ("thuowrk⌫.", "thuở."),
        ])
    func slipDeleted(_ keys: String, _ expected: String) {
        var s = InPlaceSession()
        s.type(keys)
        #expect(s.doc.text == expected)
        #expect(s.overCalls == 0)
    }

    /// The app shows a suggestion after the word, selected, and ⌫ deletes that, not the letter.
    @Test(
        "⌫ dismissed a suggestion: the letters shown stay",
        arguments: ["nguwowif", "with", "tieengs", "boon", "wi", "windows", "mwoif"],
        ["", "t", "n", "nh", "ban", "t⌫", "t⌫h", "kh", "app"])
    func suggestionDismissed(_ word: String, _ rest: String) {
        for (end, after) in [(" ", " "), (".", "."), ("⏎", "\n")] {
            for addMarks in [true, false] {
                for suggestsAgain in [true, false] where !suggestsAgain || end != "⏎" {
                    var s = InPlaceSession("Xin ")
                    s.composer.addMarksEnabled = addMarks
                    s.composer.wordEndDelivery = .given
                    s.type(word)
                    let shown = s.doc.text
                    Self.suggest(in: s.doc)
                    s.type("⌫" + rest)
                    let typed = rest.replacingOccurrences(of: "t⌫", with: "")
                    if suggestsAgain { Self.suggest(in: s.doc) }
                    s.type(end)
                    #expect(s.doc.text == shown + typed + after)
                    #expect(s.overCalls == 0)
                }
            }
        }
    }

    private static func suggest(in doc: FakeDocument) {
        doc.text += " ta"
        doc.cursor += 3
        doc.selectionLength = 3
    }

    @Test("⌫ deleted a Return the app kept: the letters shown stay")
    func unseenReturnDeleted() {
        for word in TypingCase.words {
            for end in [" ", ", ", ".", "n ", "nh ", "n⌫ "] {
                let text = TypingCase(keys: word.keys + "↩⌫" + end, expected: nil).typed().text
                let typed = end.replacingOccurrences(of: "n⌫", with: "")
                #expect(text == word.shown + typed, "\(word.keys)")
            }
        }
    }

    @Test("no caret followed: the text read tells what ⌫ deleted", arguments: [true, false])
    func caretNotFollowed(_ suggests: Bool) {
        var s = InPlaceSession("Xin ")
        s.composer.addMarksEnabled = false
        s.composer.wordEndDelivery = .given
        s.composer.activation.probedEarly = true
        s.type("withq")
        if suggests { Self.suggest(in: s.doc) }
        s.type("⌫")
        #expect(s.composer.tracker.followed.caret == nil)
        s.type(" ")
        #expect(s.doc.text == (suggests ? "Xin ưithq " : "Xin with "))
        #expect(s.overCalls == 0)
    }

    @Test(
        "an app late since the ⌫ answers as if the ⌫ had deleted something else: the word stays as shown",
        arguments: [
            ("withq⌫", "ưithq", "ưith"), ("witq⌫h", "ưitqh", "ưith"),
            ("windoes⌫⌫ws", "ưindow", "ưindows"),
        ])
    func lateSinceTheBackspace(_ keys: String, _ answered: String, _ shown: String) {
        var s = LateSession()
        s.type("Xin " + keys)
        s.type(" ", answeredFrom: "Xin " + answered)
        s.type("tooi ")
        #expect(s.appText == "Xin \(shown) tôi ")
        #expect(s.overCalls == 0)
    }

    @Test("a replacement after the ⌫ puts the caret of the app where it is followed")
    func replacementAfterTheBackspace() {
        // Late at the second "o", which marks the first, and at the Space, before that mark.
        var s = LateSession()
        s.type("Xin gopd⌫⌫")
        s.type("o", answeredFrom: "Xin gopd")
        s.type("d")
        s.type(" ", answeredFrom: "Xin go")
        #expect(s.appText == "Xin good ")
        #expect(s.overCalls == 0)
    }

    @Test("an answer nothing explains changes neither the word nor the caret followed")
    func unexplainedAnswer() {
        var s = LateSession()
        s.type("Xin withq⌫")
        s.type(" ", answeredFrom: "Xin một")
        s.type("tooi ")
        #expect(s.appText == "Xin ưith tôi ")
    }

    /// "Xin ưitq" ends where "Xin ưith" does, so an app that shows it at the Space may still lack
    /// the ⌫ and the "h" at the next word.
    @Test("an answer at the followed caret after a ⌫ does not make the app on time")
    func answerFromBeforeTheBackspace() {
        var s = LateSession()
        s.type("Xin witq⌫h")
        s.type(" ", answeredFrom: "Xin ưitq")
        s.type("to")
        s.type("o", answeredFrom: "Xin ưitq")
        s.type("i ")
        #expect(s.appText == "Xin with tôi ")
        #expect(s.overCalls == 0)
    }

    @Test(
        "a key that makes the word what the screen shows already sends nothing",
        arguments: [("woq⌫", "ươ"), ("nguwoif⌫", "ngườ")])
    func keyChangesNothingShown(_ keys: String, _ shown: String) {
        var s = InPlaceSession()
        s.type(keys)
        let calls = s.doc.calls.count
        s.type("w")
        #expect(s.doc.text == shown)
        #expect(!s.doc.calls[calls...].contains { if case .insert = $0 { true } else { false } })
        #expect(s.consumed.last == true)
    }
}
