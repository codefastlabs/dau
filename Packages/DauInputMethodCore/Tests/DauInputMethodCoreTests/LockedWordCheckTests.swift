import Foundation
import Testing

@testable import DauInputMethodCore

/// D11 "Từ đã hết hợp lệ" after D20 started a word right after other letters: the text before
/// the caret ends with the engine's word, so the check keeps it and D4 restores it as typed.
@Suite("InPlaceComposer: the locked-word check keeps a word D20 started after other letters (D11)")
struct LockedWordCheckTests {
    @Test(
        "⌫ back into a word D4 left as typed, then other letters: the new word restores alone",
        arguments: [
            ("africa ⌫⌫⌫⌫⌫⌫erica ", "aerica "),
            ("interest ⌫⌫⌫⌫⌫⌫⌫eerest ", "ineerest "),
            ("address ⌫⌫⌫⌫⌫⌫⌫e⌫ddress ", "address "),
        ], [0.01, 0.08])
    func newWordAfterLetters(_ typed: (keys: String, text: String), interval: TimeInterval) {
        var s = InPlaceSession()
        s.interval = interval
        s.type(typed.keys)
        #expect(s.doc.text == typed.text)
        #expect(!s.kinds.contains(.resync) && !s.kinds.contains(.resyncPass))
        #expect(s.overCalls == 0)
    }

    /// What Chrome and Firefox were logged to answer at the check, on a page that stops for 300 ms
    /// every second (docs/internal/Compatibility.md 5.2): an older text, in Chrome with the letter
    /// typed last after it.
    @Test(
        "a busy page answers with an older text: late, and the word keeps its keys",
        arguments: [
            // Chrome. Two edits missing: the mark or the letter before the last one.
            ("large", 4, "lag"), ("history", 5, "hío"), ("however", 5, "hơv"),
            ("research", 5, "réa"),
            ("service", 6, "sẻvc"), ("report", 4, "reo"), ("register", 4, "rei"),
            ("course", 3, "cu"),
            ("story", 2, "t"), ("after", 4, "àe"),
            // Chrome, three or four, at a person's pace.
            ("after", 4, "ae"), ("after", 4, "e"), ("power", 4, "pe"), ("paper", 4, "pe"),
            ("large", 4, "lg"), ("report", 4, "ro"), ("winter", 4, "ưt"), ("winter", 4, "t"),
            ("sister", 5, "sie"), ("sister", 5, "se"), ("history", 5, "hio"), ("service", 6, "sẻc"),
            ("course", 3, "u"), ("register", 4, "i"), ("yesterday", 7, "yétd"),
            // Firefox, one to four.
            ("first", 2, "f"), ("server", 5, "sẻv"), ("history", 5, "hí"), ("register", 4, "re"),
            ("history", 5, "hi"), ("however", 5, "ho"), ("yesterday", 7, "yét"),
            ("register", 4, "r"),
            ("other", 3, ""), ("course", 3, ""), ("winter", 4, ""),
        ])
    func busyPageAnswersWithOlderText(_ word: String, _ typed: Int, _ shown: String) {
        var s = InPlaceSession()
        s.interval = 0.08
        s.type("Would " + word.prefix(typed))
        let answer = "Would " + shown
        s.doc.loggedSelections = [NSRange(location: answer.utf16.count, length: 0)]
        s.doc.oddText = answer
        s.type(String(word.dropFirst(typed).prefix(1)))
        #expect(s.doc.loggedSelections.isEmpty, "the key asks")
        s.doc.oddText = nil
        s.type(word.dropFirst(typed + 1) + " ")
        #expect(s.doc.text == "Would " + word + " ")
        #expect(s.overCalls == 0)
    }

    /// The app ran two ⌫ the input method was not told of, as Terminal does. The text then lacks two
    /// letters before the one typed last, as the cache of a busy Chrome page; but the app answered on
    /// time after them, so it lacks none.
    @Test(
        "letters deleted unseen since an answer on time are gone, not late", arguments: [0.08, 0.2])
    func deletedUnseenSinceOnTime(_ interval: TimeInterval) {
        var s = InPlaceSession()
        s.interval = interval
        s.type("new, ys")
        s.doc.defaultAction(.backspace)
        s.doc.defaultAction(.backspace)
        s.type("ys ")
        #expect(s.doc.text == "new,ý ")
        #expect(s.overCalls == 0)
    }
}
