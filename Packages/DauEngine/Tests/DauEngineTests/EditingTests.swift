import Testing

@testable import DauEngine

@Suite("5. Backspace, word length, capitals, digits")
struct EditingTests {
    /// D32: Backspace deletes the last letter shown with every mark on it.
    @Test(arguments: [
        Case("hoaf⌫", "ho"), Case("hoaf⌫ ", "ho "), Case("vieetj⌫", "việ"),
        Case("vieetj⌫⌫", "vi"), Case("as⌫", ""), Case("⌫", ""), Case("dd⌫", ""),
        Case("quas⌫", "qu"), Case("gias⌫", "gi"), Case("hoaf⌫a", "hoa"),
        Case("hoaf⌫e", "hoe"), Case("hoaf⌫ef", "hoè"), Case("dduwowngf⌫⌫", "đườ"),
    ])
    func backspaceDeletesLetterWithItsMarks(_ c: Case) { expectTyped(c.keys, c.expected) }

    /// D32: ⌫ never moves a tone on another letter, in either placement.
    @Test(arguments: [
        Case("toans⌫", "toá"), Case("hoafn⌫", "hoà"), Case("thuyeenf⌫", "thuyề"),
        Case("nguwowif⌫", "ngườ"),
    ])
    func backspaceLeavesToneInPlace(_ c: Case) {
        expectTyped(c.keys, c.expected)
        expectTyped(c.keys, c.expected, classic)
    }

    /// D26: the double-key lock holds while the double key's letter is shown, also after
    /// ⌫, and never carries into the next word.
    @Test(arguments: [
        Case("tesst⌫s", "tess"), Case("tesst⌫s ", "tess "), Case("carrs", "cars"),
        Case("carrs⌫r", "carr"),
        Case("carrt⌫r", "carr"),
        Case("wnw⌫w", "ww"),  // "ưn" + w turns ư back into w: that letter is still shown
        Case("tesst⌫s cas", "tess cá"),
        Case("aaa⌫⌫a", "a"),  // erasing the whole word ends it, and its lock with it
    ])
    func doubleLockHoldsWhileShown(_ c: Case) { expectTyped(c.keys, c.expected) }

    /// D26: ⌫ that deletes the double key's letter releases the lock.
    @Test(arguments: [
        Case("carr⌫r", "cả"), Case("carr⌫r ", "cả "), Case("aaa⌫a", "â"), Case("aaa⌫a ", "â "),
        Case("ddd⌫d", "đ"), Case("ddd⌫d ", "đ "), Case("nhaamff⌫f", "nhầm"), Case("bass⌫f", "bà"),
        Case("tooiss⌫f", "tồi"), Case("carr⌫⌫as", "cá"), Case("carrt⌫⌫r", "cả"),
        Case("CARR⌫R", "CẢ"), Case("huaww⌫w", "hưa"),
        // Accepted consequences (D26).
        Case("tesst⌫⌫st", "tét"), Case("tesst⌫⌫st ", "tét "), Case("passs⌫⌫ssword", "pasword"),
        Case("tesst⌫⌫sst ", "test "),  // to keep the keys, double again
        Case("carr⌫r⌫r", "cr"),  // ⌫ on "cả" drops "ả" (D32)
        Case("ofif⌫⌫ffice.", "ofice."),  // the simulator's "office": "ff" is a double again
    ])
    func backspaceReleasesDoubleLock(_ c: Case) { expectTyped(c.keys, c.expected) }

    /// D26 × D32: the releasing ⌫ itself changes no other letter.
    @Test(arguments: [
        "carr", "aaa", "ddd", "nhaamff", "bass", "tooiss", "tesst⌫", "hoaff", "tooiff",
    ])
    func releasingBackspaceUnchanged(_ keys: String) {
        var t = Typist()
        t.type(keys)
        let shown = t.engine.shown
        #expect(t.engine.lockedByDouble)
        t.engine.backspace()
        #expect(t.engine.shown == Array(shown.dropLast()))
        #expect(!t.engine.lockedByDouble)
    }

    /// D33: deleting the whole overflowed word ends the unchanged-typing state.
    @Test(arguments: [
        Case("permission⌫⌫⌫⌫⌫⌫⌫⌫⌫⌫vieetj", "việt"),
        Case("permission⌫⌫⌫⌫⌫⌫⌫⌫⌫⌫vieetj ", "việt "),
        Case("Permission⌫⌫⌫⌫⌫⌫⌫⌫⌫⌫Vieetj", "Việt"),
        Case("permission⌫⌫⌫⌫⌫⌫⌫⌫⌫⌫⌫vieetj", "việt"),  // extra ⌫ on an empty field
        Case("permissionsx⌫⌫⌫⌫⌫⌫⌫⌫⌫⌫⌫⌫vieetj", "việt"),  // typed past the overflow key
    ])
    func overflowEndsWhenEmptied(_ c: Case) { expectTyped(c.keys, c.expected) }

    @Test func overflowEndsWhenEmptiedVNI() {
        expectTyped("permission⌫⌫⌫⌫⌫⌫⌫⌫⌫⌫vie6t5", "việt", vni)
    }

    /// D33: partial deletion keeps the unchanged-typing state.
    @Test(arguments: [
        Case("permission⌫vieetj", "permissiovieetj"),
        Case("permission⌫⌫⌫⌫⌫⌫⌫⌫⌫vieetj", "pvieetj"),
        Case("permissionsx⌫⌫vieetj", "permissionvieetj"),
    ])
    func overflowKeptWhenPartlyDeleted(_ c: Case) { expectTyped(c.keys, c.expected) }

    /// D30: the spelling lock is recomputed from what is left after Backspace.
    @Test(arguments: [
        Case("Hask", "Hák"), Case("Hask⌫n", "Hán"), Case("Hask⌫nf", "Hàn"),
        Case("cek⌫⌫as", "cá"),
    ])
    func spellingLockRecomputed(_ c: Case) { expectTyped(c.keys, c.expected) }

    /// D32 + D4: ⌫ takes the keys of the letter it deletes, so a word that is not Vietnamese
    /// ends as the keys of the letters left.
    @Test(arguments: [
        Case("withq⌫ ", "with "), Case("serverr⌫ ", "server "), Case("deepp⌫ ", "deep "),
        Case("windoes⌫⌫ws ", "windows "), Case("Sunrisr⌫e ", "Sunrise "),
        Case("WITHQ⌫ ", "WITH "), Case("withq⌫.", "with."), Case("withq⌫⏎", "with\n"),
        Case("boon⌫t ", "boot "),  // the slip reads as Vietnamese too ("bôn")
        Case("withqq⌫ ", "withq "), Case("withq⌫⌫ ", "wit "), Case("withq⌫⌫h ", "with "),
        Case("wiq⌫tq⌫hq⌫ ", "with "),
        Case("worryq⌫ ", "worry "), Case("tesstq⌫ ", "test "), Case("goossensx⌫ ", "goossens "),
    ])
    func backspaceKeepsTheKeysOfTheLettersLeft(_ c: Case) { expectTyped(c.keys, c.expected) }

    /// As above, for a deleted letter that carried a mark: the mark's key goes with it, and a
    /// mark on another letter keeps its key.
    @Test(arguments: [
        Case("ddoaf⌫k ", "ddok "), Case("dedr⌫eq ", "ddeq "), Case("tooss⌫k ", "took "),
        Case("burstsk⌫⌫k ", "butk "),  // the double s undid the tone of r too
        Case("bosoms⌫k ", "boomk "),  // the double s undid the tone of the other s, not the hat
        Case("toans⌫k ", "toask "), Case("vieet⌫k ", "vieek "), Case("tieengs⌫⌫ ", "tiees "),
        Case("Hasak⌫i ", "Hasai "), Case("ddeq⌫p ", "ddep "),
    ])
    func backspaceTakesTheKeysOfTheMarksToo(_ c: Case) { expectTyped(c.keys, c.expected) }

    /// D11 "⌫ trong từ": where it is not known what a ⌫ deleted, the word goes on from the text shown.
    /// Neither its end nor its next letter gives back what the keys left would make of it.
    @Test(arguments: [
        ("nguwowif⌫", "ngườ"), ("toans⌫", "toá"), ("hoafn⌫", "hoà"), ("serverr⌫", "sẻver"),
        ("withq⌫", "ưith"), ("thuowrk⌫", "thưở"), ("buafn⌫", "buà"),
    ])
    func goesOnFromTheTextShown(_ keys: String, _ shown: String) {
        var engine = VietEngine()
        for key in keys.unicodeScalars {
            if key == "⌫" { engine.backspace() } else { _ = engine.handle(key) }
        }
        engine.goOnFromTextShown()
        #expect(String(String.UnicodeScalarView(engine.shown)) == shown)
        var next = engine
        #expect(engine.endWord() == .passThrough)
        #expect(next.handle("h") == .passThrough)
    }

    /// D32: ⌫ leaves the tone where the deleted letter had put it; the next key, a word end
    /// too, puts it where the keys left do.
    @Test func toneReturnsAtTheNextKey() {
        expectTyped("muafn⌫", "muà")
        expectTyped("muafn⌫ ", "mùa ")
        expectTyped("muafn⌫⌫", "mu")
        expectTyped("muafn⌫z ", "mua ")
        expectTyped("muafnq⌫⌫.", "mùa.")
        expectTyped("muafn⌫q⌫ ", "mùa ")
        expectTyped("hoafn⌫", "hoà", classic)
        expectTyped("hoafn⌫ ", "hòa ", classic)
        expectTyped("hoafn⌫n ", "hoàn ", classic)
        expectTyped("hoafn⌫k ", "hoafk ", classic)
        expectTyped("biens⌫", "bié")
        expectTyped("biens⌫k ", "biesk ")
    }

    /// D32 × D35: as above for the "ươ" that a letter after it had made of "ưo" or "uơ".
    @Test(arguments: [
        Case("woq⌫", "ươ"), Case("woq⌫rk ", "work "), Case("woq⌫uld ", "would "),
        Case("woq⌫q⌫rk ", "work "), Case("worlq⌫⌫ld ", "world "), Case("twoq⌫ ", "two "),
        Case("woq⌫⌫ith ", "with "), Case("thuowrk⌫", "thưở"), Case("thuowrk⌫ ", "thuở "),
        Case("thuowrk⌫⌫", "thư"), Case("nguowif⌫", "ngườ"), Case("nguowif⌫i ", "người "),
        Case("nguowif⌫ ", "nguờ "), Case("nguowif⌫k ", "nguowfk "),
    ])
    func hornedPairReturnsAtTheNextKey(_ c: Case) { expectTyped(c.keys, c.expected) }

    /// D32: the keys left need not be the first ones: the o that made ô of an o goes with it, the
    /// w after it stays ("uoow" is "ươ", D28).
    @Test(arguments: [
        Case("nguoowif⌫⌫", "ngư"), Case("nguoowif⌫⌫ ", "ngư "), Case("nguoowif⌫⌫⌫a ", "nga "),
        Case("nguoowif⌫⌫⌫ ", "ng "), Case("dduoowcj⌫⌫⌫i ", "đi "),
        Case("nguooiwf⌫⌫⌫⌫ ", "n "), Case("nguooiwf⌫⌫⌫uowif ", "người "),
        Case("deeds⌫", "đ"), Case("deeds⌫eq ", "ddeq "), Case("carcass⌫k ", "cacak "),
    ])
    func backspaceKeepsKeysTypedAfterTheLetter(_ c: Case) { expectTyped(c.keys, c.expected) }

    @Test func backspaceKeepsTheKeysInVNI() {
        expectTyped("d9i5q⌫nk ", "d9i5nk ", vni)
        expectTyped("a11⌫q ", "aq ", vni)
        expectTyped("nguo6i72⌫⌫ ", "ngư ", vni)
        expectTyped("windowsq⌫ ", "windows ", vni)
    }

    /// `lastShown` is the character the app's own Delete would remove (D32).
    @Test func lastShownTracksTheScreen() {
        var engine = VietEngine()
        #expect(engine.lastShown == nil)
        for key in "hoaf".unicodeScalars { _ = engine.handle(key) }
        #expect(engine.lastShown == "à")
        engine.backspace()
        #expect(engine.lastShown == "o")
        _ = engine.handle(" ")
        #expect(engine.lastShown == nil)
        var seeded = VietEngine()
        let seededOK = seeded.seed(displayed: "hoa\u{0300}".unicodeScalars)
        #expect(seededOK)
        #expect(seeded.lastShown == "\u{0300}")
    }

    /// D33: 7 letters is the longest syllable ("nghiêng").
    @Test(arguments: [
        Case("nghieeng ", "nghiêng "), Case("nghieengf ", "nghiềng "),
        Case("supercalifragilistic ", "supercalifragilistic "),
    ])
    func sevenLetters(_ c: Case) { expectTyped(c.keys, c.expected) }

    /// D33: an 8th letter restores the keys typed at once and the rest passes through.
    @Test func overflowRestoresImmediately() {
        var t = Typist()
        t.type("Sunrisea")  // "Sủnise" + "a" → 7 letters (8 keys), still transformed
        #expect(t.string == "Sủnisea")
        t.type("a")  // 8th letter
        #expect(t.string == "Sunriseaa")
        t.type("ss ")
        #expect(t.string == "Sunriseaass ")
    }

    /// D33 with auto restore off: the word only stops transforming.
    @Test func overflowWithoutAutoRestore() {
        var t = Typist(noRestore)
        t.type("Sunrisea")
        #expect(t.string == "Sủnisea")
        t.type("a")
        #expect(t.string == "Sủniseaa")
        t.type("ss ")
        #expect(t.string == "Sủniseaass ")
    }

    @Test func longWordsLoseNothing() {
        let word = String(repeating: "vieetj", count: 7)  // 42 keys
        expectTyped(word + " ", word + " ")
        let keys = "a" + String(repeating: "sf", count: 20) + " "  // tone toggles only
        expectTyped(keys, keys)
    }

    /// D34: transform and tone keys never change a letter's case; the first key sets it.
    @Test(arguments: [
        Case("VIEETJ", "VIỆT"), Case("Vieetj", "Việt"), Case("Dd", "Đ"), Case("DD", "Đ"),
        Case("dD", "đ"), Case("aA", "â"), Case("Aa", "Â"), Case("aW", "ă"), Case("W", "Ư"),
        Case("NGUOIWF", "NGƯỜI"), Case("NguoiWF", "Người"), Case("Hoaf", "Hoà"),
        Case("THUOWR", "THUỞ"), Case("ViEeTj", "ViỆT"), Case("SUNRISE ", "SUNRISE "),
        Case("Sunrise ", "Sunrise "),
    ])
    func letterCase(_ c: Case) { expectTyped(c.keys, c.expected) }

    /// Digits are part of the word; a word with a digit is not Vietnamese (D30, D4).
    @Test(arguments: [
        Case("a1 ", "a1 "), Case("2024 ", "2024 "), Case("h2o ", "h2o "),
        Case("as1", "á1"), Case("as1 ", "as1 "), Case("vie1t", "vie1t"), Case("2as", "2as"),
    ])
    func digits(_ c: Case) { expectTyped(c.keys, c.expected) }
}
