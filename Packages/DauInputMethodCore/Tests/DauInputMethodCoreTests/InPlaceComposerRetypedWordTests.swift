import Foundation
import DauShared
@testable import DauInputMethodCore
import Testing

/// D20 "Gõ lại chữ vừa xoá": ⌫ back into a word D4 left as typed, then the first letter ⌫
/// deleted typed again, goes on as if every key of the word were typed again.
@Suite("InPlaceComposer: D20, the letters ⌫ deleted from a word D4 left as typed, typed again")
struct InPlaceComposerRetypedWordTests {
    @Test("the word comes out as typing its keys again", arguments: [
        ("their ⌫⌫⌫ir ", "their "),
        ("their ⌫⌫⌫irs ", "theirs "),
        ("their,⌫⌫⌫ir,", "their,"),
        ("their⏎⌫⌫⌫ir ", "their "),
        ("goossens ⌫⌫⌫⌫⌫⌫ssens ", "goossens "),
        ("oroonoko ⌫⌫⌫⌫⌫⌫onoko ", "oroonoko "),
        ("interest ⌫⌫⌫⌫⌫⌫⌫terest ", "interest "),   // past 7 letters (D33)
        ("interest⏎⌫⌫⌫⌫⌫⌫⌫terest ", "interest "),
        ("pressure ⌫⌫⌫⌫⌫⌫⌫⌫ressure ", "pressure "),
        ("ddungsg ⌫⌫⌫s ", "đúng "),                  // a stray letter fixed after Space
        ("ddungsg ⌫⌫⌫⌫⌫⌫ungs ", "đúng "),
        // The remembered composition (D20 "Từ D4 vừa khôi phục sau gõ đúp") takes the first
        // key only; the next deleted letter typed again goes back to the word's keys.
        ("defender ⌫⌫⌫er ", "defender "),
        ("defenders ⌫⌫⌫⌫ers ", "defenders "),
        ("beseech ⌫⌫⌫⌫ech ", "beseech "),
        ("caracas ⌫⌫⌫as ", "caracas "),
        ("karajan ⌫⌫⌫an ", "karajan "),
        ("defender ⌫⌫⌫e⌫er ", "defender "),   // ⌫ over what the composition showed
        ("express ⌫⌫s⌫s ", "express "),
    ])
    func retyped(_ keys: String, _ expected: String) {
        var s = InPlaceSession()
        s.type(keys)
        #expect(s.doc.text == expected)
        #expect(s.overCalls == 0)
    }

    @Test("another letter, or an upper-case key after a lower-case letter (exception (a)), follows D20 as usual",
          arguments: [
        ("hocf ⌫⌫j ", "học "),
        ("xinChaof ⌫⌫⌫⌫⌫⌫Chaof ", "xinChào "),
        ("hoff ⌫⌫f ", "hò "),    // fixing a mistaken double key (D26)
        ("carr ⌫⌫r ", "cả "),
        ("nhaamff ⌫⌫f ", "nhầm "),
        ("their ⌫⌫⌫e ", "thê "),
        ("defender ⌫⌫⌫en ", "defenden "),    // the second key is not the next deleted letter
    ])
    func notRetyped(_ keys: String, _ expected: String) {
        var s = InPlaceSession()
        s.type(keys)
        #expect(s.doc.text == expected)
        #expect(s.overCalls == 0)
    }

    @Test("the key replaces the word in one insertText after the D20 read (N3)")
    func oneReplacement() {
        var s = InPlaceSession()
        s.type("ddungsg ⌫⌫⌫")
        #expect(s.doc.text == "ddung")
        let before = s.doc.calls.count
        s.type("s")
        #expect(s.doc.text == "đúng")
        let made = s.calls(since: before)
        #expect(made.filter { if case .insert = $0 { true } else { false } }.count == 1)
        #expect(made.filter { if case .read = $0 { true } else { false } }.count == 1)
    }

    @Test("the next deleted letter after the remembered composition replaces its word in one insertText, no read (N3)")
    func afterCompositionOneReplacement() {
        var s = InPlaceSession()
        s.type("defender ⌫⌫⌫e")
        #expect(s.doc.text == "đền")
        let before = s.doc.calls.count
        s.type("r")
        var fresh = InPlaceSession()
        fresh.type("defender")
        #expect(s.doc.text == fresh.doc.text)
        let made = s.calls(since: before)
        #expect(made.filter { if case .insert = $0 { true } else { false } }.count == 1)
        #expect(made.filter { if case .read = $0 { true } else { false } }.isEmpty)
    }

    @Test("a mark key after the word went back to its keys does not read again: Dấu wrote that word (N3)")
    func afterCompositionNoExtraRead() {
        var s = InPlaceSession()
        s.type("defenders ⌫⌫⌫⌫er")
        let before = s.doc.calls.count
        s.type("s ")
        #expect(s.doc.text == "defenders ")
        #expect(s.calls(since: before).filter { if case .read = $0 { true } else { false } }.isEmpty)
    }

    @Test("a click or an arrow between ⌫ and the key forgets the word")
    func eventsForget() {
        do {
            var s = InPlaceSession()
            s.type("ddungsg ⌫⌫⌫")
            s.click()
            s.type("s ")
            #expect(s.doc.text == "ddungs ")
        }
        do {
            var s = InPlaceSession()
            s.type("ddungsg ⌫⌫⌫←s ")
            #expect(s.doc.text == "ddungs ")
        }
    }

    @Test("off with Thêm dấu cho từ đã gõ (D20) off")
    func offWithoutAddMarks() {
        var settings = DauSettings.defaults
        settings.addMarksToTypedWords = false
        var s = InPlaceSession(settings: settings)
        s.type("their ⌫⌫⌫ir ")
        #expect(s.doc.text == "theỉ ")
    }
}
