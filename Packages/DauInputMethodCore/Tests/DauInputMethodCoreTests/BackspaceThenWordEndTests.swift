import DauEngine
import DauShared
import Foundation
import Testing

@testable import DauInputMethodCore

/// D32 × D4: the end of a word a ⌫ went into, and what the app had put after that word
/// (D11 "⌫ trong từ").
@Suite("In-place mode: the end of a word with a ⌫ in it")
struct BackspaceThenWordEndTests {
    /// The least a person takes to click or to undo with the mouse and type on, seconds.
    static let reach = 0.5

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

    /// The app shows a suggestion after the word, selected, and ⌫ deletes that, not the letter:
    /// the word goes on as if neither had been there.
    @Test(
        "⌫ dismissed a suggestion: the word is as typed",
        arguments: ["nguwowif", "with", "tieengs", "boon", "wi", "windows", "mwoif", "hoc"],
        ["", "t", "n", "nh", "ban", "t⌫", "t⌫h", "kh", "app", "j"])
    func suggestionDismissed(_ word: String, _ rest: String) {
        for end in [" ", ".", "⏎"] {
            for addMarks in [true, false] {
                for suggestsAgain in [true, false] where !suggestsAgain || end != "⏎" {
                    var s = InPlaceSession("Xin ")
                    var plain = InPlaceSession("Xin ")
                    s.composer.addMarksEnabled = addMarks
                    plain.composer.addMarksEnabled = addMarks
                    s.composer.wordEndDelivery = .given
                    s.type(word)
                    Self.suggest(in: s.doc)
                    s.type("⌫")
                    #expect(s.backspaceTargets.last == .suggestion)
                    s.type(rest)
                    if suggestsAgain { Self.suggest(in: s.doc) }
                    s.type(end)
                    plain.type(word + rest + end)
                    #expect(s.doc.text == plain.doc.text)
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

    /// Zed 5.13 (Compatibility.md): a Return pressed by mistake and deleted again. The keys after it go
    /// on the word as they do where the input method sees that Return.
    @Test(
        "⌫ deleted a Return the app kept: the next keys go on the word",
        arguments: [
            "to↩⌫is ", "vie↩⌫etj ", "tooi ↩⌫⌫s ", "tooi ↩⌫s ", "tooi, ↩⌫ banj ", "to↩↩⌫⌫is ",
            "tooi ↩↩⌫⌫⌫s ", "to↩⌫⌫as ", "po↩⌫wer ", "power ↩⌫⌫⌫r ", "wor↩⌫ks ", "windows ↩⌫⌫⌫ws ",
            "to↩⌫i↩⌫s ", "hocj ↩⌫⌫⌫c ", "too⌫↩⌫is ", "tooi ⌫↩⌫s ", "tooi  ⌫↩⌫⌫s ", "hocj↩⌫⌫⌫↩⌫ooc ",
        ])
    func goesOnAfterUnseenReturn(_ keys: String) {
        let seen = keys.replacingOccurrences(of: "↩", with: "⏎")
        for method in [DauSettings.TypingMethod.telex, .simpleTelex] {
            var settings = DauSettings.defaults
            settings.typingMethod = method
            let text = TypingCase(keys: keys, expected: nil).typed(settings).text
            #expect(text == TypingCase(keys: seen, expected: nil).typed(settings).text)
        }
    }

    @Test("the app still shows that Return at the next ⌫: it is not a second one")
    func lateSinceTheReturnDeleted() {
        var s = LateSession()
        s.type("Xin tooi ")
        s.appEdit("Xin tôi \n")
        s.type("⌫")
        s.type("⌫", answeredFrom: "Xin tôi \n")
        s.type("s ")
        #expect(s.appText == "Xin tối ")
        #expect(s.overCalls == 0)
    }

    @Test("⌫ after a Return the app kept deletes the whole indentation: the next word stands alone")
    func indentationDeleted() {
        for (before, after) in [("tooi ", "s"), ("defender ", "r"), ("to", "is")] {
            var s = InPlaceSession()
            s.type(before)
            let line = s.doc.text
            s.doc.text += "\n        "
            s.doc.cursor = s.doc.text.utf16.count
            s.type("⌫")
            s.doc.text = line + "\n    "
            s.doc.cursor = s.doc.text.utf16.count
            s.type(after + " ")
            var alone = InPlaceSession()
            alone.type(after + " ")
            #expect(s.doc.text == line + "\n    " + alone.doc.text)
            #expect(s.overCalls == 0)
        }
    }

    @Test("the same for every word: ⌫ over an unseen Return, then a letter or a mark")
    func goesOnAfterUnseenReturnInEveryWord() {
        for word in TypingCase.words where word.keys.count > 2 {
            for cut in 1..<word.keys.count {
                let (head, tail) = (word.keys.prefix(cut), word.keys.dropFirst(cut))
                let seen = TypingCase(keys: "\(head)⏎⌫\(tail) ", expected: nil).typed().text
                let unseen = TypingCase(keys: "\(head)↩⌫\(tail) ", expected: nil).typed().text
                #expect(unseen == seen, "\(head)↩⌫\(tail)")
            }
        }
    }

    @Test("no caret followed: a selection tells what ⌫ deletes", arguments: [true, false])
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
        #expect(s.doc.text == (suggests ? "Xin withq " : "Xin with "))
        #expect(s.overCalls == 0)
    }

    /// What Chrome answers on a page busy since the ⌫ (Compatibility.md 5.2): the text the ⌫ was
    /// typed in, as an app whose ⌫ dismissed a suggestion does.
    @Test(
        "an app late since the ⌫: the word ends as its keys",
        arguments: [
            ("withq⌫", "ưithq", "with"), ("serverr⌫", "sẻverr", "server"),
            ("buafn⌫", "buàn", "bùa"), ("thuowrk⌫", "thưởk", "thuở"),
            ("witq⌫h", "ưitqh", "with"), ("windoes⌫⌫ws", "ưindow", "windows"),
        ])
    func lateSinceTheBackspace(_ keys: String, _ answered: String, _ expected: String) {
        var s = LateSession()
        s.type("Xin " + keys)
        s.type(" ", answeredFrom: "Xin " + answered)
        s.type("tooi ")
        #expect(s.appText == "Xin \(expected) tôi ")
        #expect(s.overCalls == 0)
    }

    /// The same page busy since before the word: Chrome's cache answers the text before it and the
    /// letter inserted at the caret last, at the ⌫ and at the key right after it alike. An app on
    /// time answers elsewhere once it has applied the ⌫.
    @Test("the app answers the key after the ⌫ as it answered the ⌫: the word goes on as its keys")
    func stillAnswersAsAtTheBackspace() {
        var s = LateSession()
        s.type("Nhoms mifnh wo")
        s.type("q⌫", answeredFrom: "Nhóm mình o")
        #expect(s.last.backspaceTarget == .unknown)
        s.type("r", answeredFrom: "Nhóm mình o")
        s.type("k ")
        #expect(s.appText == "Nhóm mình work ")
        #expect(s.overCalls == 0)
    }

    @Test("⌫⌫ in an app that has not applied the first: both delete letters")
    func stillAnswersAsAtTheFirstBackspace() {
        var s = LateSession()
        s.type("Xin withqq⌫")
        s.type("⌫", answeredFrom: "Xin ưithqq")
        #expect(s.last.backspaceTarget == .letter)
        s.type(" ", answeredFrom: "Xin ưithqq")
        #expect(s.appText == "Xin with ")
        #expect(s.overCalls == 0)
    }

    /// Late as in `stillAnswersAsAtTheBackspace`, at the key that reads a word past valid (D11):
    /// the text lacks the letters since the "o", also where the caret comes out the same.
    @Test(
        "the check of a locked word answered as the ⌫ before it was: the word keeps its keys",
        arguments: [("word", "ưoq"), ("words", "ưoq")])
    func lockedWordStillAnsweredAsAtTheBackspace(_ word: String, _ answered: String) {
        var s = LateSession()
        s.type("Xin " + word + "q")
        s.type("⌫s", answeredFrom: "Xin " + answered)
        #expect(s.last.kind != .resync && s.last.kind != .resyncPass)
        s.type(" ")
        #expect(s.appText == "Xin \(word)s ")
        #expect(s.overCalls == 0)
    }

    /// The answer at the ⌫ hides that the app lacks the mark too, the "r" of "dủ": its cache holds
    /// the letter typed last over "du", and goes on so until the word ends.
    @Test("an app late since before the mark: the word ends as its keys")
    func lateSinceBeforeTheMark() {
        var s = LateSession()
        s.type("Xin dur")
        for (key, text) in [("q", "du"), ("⌫", "duq"), ("i", "duq"), ("n", "dui"), ("g", "dun")] {
            s.type(key, answeredFrom: "Xin " + text)
        }
        #expect(s.appText == "Xin dủing")
        s.type(" ", answeredFrom: "Xin dug")
        #expect(s.appText == "Xin during ")
        #expect(s.overCalls == 0)
    }

    /// Edit > Undo with the mouse brings the letter back, and the app answers as a late one would.
    @Test("the ⌫ undone without the input method: the letters shown stay")
    func backspaceUndoneUnseen() {
        var s = LateSession()
        s.type("Xin withq⌫")
        s.appEdit("Xin ưithq")
        s.interval = Self.reach
        s.type(" ")
        #expect(s.appText == "Xin ưithq ")
        #expect(s.overCalls == 0)
    }

    /// D20 off: no caret is followed in the first word after a Return.
    @Test("no caret followed, the word itself selected and deleted: the line break before it stays")
    func selectedWordWithNoCaretFollowed() {
        var s = InPlaceSession()
        s.composer.addMarksEnabled = false
        s.composer.wordEndDelivery = .given
        s.type("chaof⏎la")
        s.doc.selectionLength = 2
        s.type("⌫")
        #expect(s.backspaceTargets.last == .unknown)
        s.type("sao ")
        #expect(s.doc.text == "chào\nsao ")
        #expect(s.overCalls == 0)
    }

    @Test(
        "a suggestion of one letter right after a ⌫ is no part of that ⌫", arguments: ["a", "ab"])
    func suggestionAfterBackspace(_ suggestion: String) {
        var s = InPlaceSession("Xin ")
        s.type("set⌫")
        s.doc.text += suggestion
        s.doc.cursor += suggestion.utf16.count
        s.doc.selectionLength = suggestion.utf16.count
        s.type("⌫e ")
        #expect(s.doc.text == "Xin sê ")
        #expect(s.overCalls == 0)
    }

    @Test(
        "an app that gives no text: ⌫ reads once, and not at all once reads are given up (N3, D20)")
    func noTextAtTheBackspace() {
        for (keys, givenUp, reads) in [("withqq⌫", false, 1), ("hoc←withqq⌫", true, 0)] {
            var s = InPlaceSession("Xin ")
            s.doc.noText = givenUp
            s.type(keys)
            #expect(s.composer.readUnavailable == givenUp)
            s.doc.defaultAction(.endWord)
            s.doc.noText = true
            let before = s.reads
            s.type("⌫")
            #expect(s.reads - before == reads, "\(keys)")
            #expect(s.overCalls == 0, "\(keys)")
        }
    }

    @Test("a selection elsewhere than right after the word is no suggestion")
    func selectionElsewhere() {
        var s = InPlaceSession()
        s.type("Xin with")
        s.doc.selectionLength = 4
        s.type("⌫")
        #expect(s.backspaceTargets.last == .unknown)
        s.type("laf ")
        #expect(s.doc.text == "Xin là ")
    }

    /// Retyping a letter ⌫ deleted goes on (D20 "Gõ lại chữ vừa xoá") over a suggestion between two.
    @Test("⌫ dismissed a suggestion between two letters typed again: they stay as typed")
    func suggestionBetweenRetypedLetters() {
        var s = InPlaceSession()
        s.type("defender ⌫⌫⌫e")
        Self.suggest(in: s.doc)
        s.type("⌫r ")
        #expect(s.doc.text == "defender ")
        #expect(s.overCalls == 0)
    }

    /// A field counting from the start of the line has the caret in the same place at the ⌫ and, the
    /// Return the app ran itself typed again, at the key after it, as a late app has.
    @Test(
        "the answer of the ⌫ again, with other text before it: a new word begins",
        arguments: ["", "- "])
    func sameAnswerOtherText(_ line: String) {
        var s = LateSession()
        s.type("Xin with")
        s.appEdit(line)
        s.type("⌫")
        s.appEdit(line)
        s.type("wng ")
        #expect(s.appText == line + "ưng ")
        #expect(s.overCalls == 0)
    }

    /// The first letter that would make the word change at its end is sent as a replacement to tell the
    /// kind of field (N3 "Ngoại lệ dò loại ô"), in the place the ⌫ left.
    @Test(
        "⌫ deleted a Return the app kept, then a letter that probes the field: it goes in as typed",
        arguments: [WordEndDelivery.unknown, .given])
    func probeAfterKeptReturn(_ delivery: WordEndDelivery) {
        var s = InPlaceSession()
        s.composer.wordEndDelivery = delivery
        s.type("wi")
        s.doc.defaultAction(.endWord)
        s.type("⌫n")
        #expect(s.doc.text == "ưin")
        #expect(s.overCalls == 0)
    }

    /// In an app that gave Returns before, only the key after the ⌫ finds that one was kept.
    @Test("⌫ deleted a Return kept after a retyped letter: the word goes on from the text shown")
    func keptReturnAfterRetypedLetter() {
        for word in ["defender", "server", "windows"] {
            for next in ["a", "r", "s"] {
                var s = InPlaceSession()
                s.composer.wordEndDelivery = .given
                s.type(word + " ⌫⌫⌫" + String(word.suffix(2).prefix(1)))
                let shown = s.doc.text
                s.doc.defaultAction(.endWord)
                s.type("⌫" + next)
                var plain = InPlaceSession(shown)
                plain.type(next)
                #expect(s.doc.text == plain.doc.text, "\(word), \(next)")
                #expect(s.overCalls == 0)
            }
        }
    }

    /// The Return the app ran itself stands where the letter the first ⌫ deleted was.
    @Test("⌫⌫ with a Return the app kept between them: the second deletes no letter")
    func keptReturnBetweenBackspaces() {
        // No caret is followed before the mark of "sáng", so what that mark replaced is not known.
        var s = InPlaceSession()
        s.composer.addMarksEnabled = false
        s.type("f⏎sangs⌫")
        #expect(s.backspaceTargets.last == .letter)
        s.doc.defaultAction(.endWord)
        s.type("⌫")
        #expect(s.backspaceTargets.last == .unknown)
        #expect(s.overCalls == 0)

        // The second also looks for the word end that Return was (D4), in the text it read.
        var t = InPlaceSession("Xin ")
        t.type("withq⌫")
        t.doc.defaultAction(.endWord)
        t.type("⌫ ")
        #expect(t.doc.text == "Xin with ")
        #expect(t.overCalls == 0)
    }

    /// JetBrains IDEs answer on time and never tell the input method of a click
    /// (JetBrainsInput.md 1.5).
    @Test(
        "a click the input method does not see, ⌫ and a space: the letters shown stay",
        arguments: [
            ("withhme", 2, "⌫", "ưith me"), ("askkme", 2, "⌫", "ák me"), ("withh", 1, "⌫", "ưit h"),
            ("withq⌫", 1, "", "ưit h"), ("withq⌫", 4, "", " ưith"),
            ("witq⌫hhme", 2, "⌫", "ưith me"), ("witq⌫hin", 2, "", "ưith in"),
        ])
    func clickIntoTheWord(_ word: String, _ back: Int, _ after: String, _ shown: String) {
        var s = InPlaceSession()
        s.composer.wordEndDelivery = .given
        s.type("Xin " + word)
        s.doc.cursor -= back
        s.doc.now += Self.reach
        s.type(after + " ")
        #expect(s.doc.text == "Xin " + shown)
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

    /// The app corrected the word itself, which the input method did not see: its keys say
    /// nothing of the letters left.
    @Test("⌫ in a word the app changed: the word goes on from the text shown")
    func changedByTheApp() {
        var s = LateSession()
        s.type("Xin withq")
        s.appEdit("Xin withal")
        s.type("⌫")
        #expect(s.last.backspaceTarget == .unknown)
        s.type(" ")
        #expect(s.appText == "Xin witha ")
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
