import Foundation
import DauEngine
import DauShared
@testable import DauInputMethodCore
import Testing

/// `⌫` Backspace; anything else is a character.
func routes(_ keys: String) -> [KeyRoute] {
    keys.unicodeScalars.map { $0 == "⌫" ? .backspace : .character($0) }
}

/// Whether the app handles `route` itself after in-place mode handled it (`outcome`): ⌫,
/// Return, Tab, reset keys and a character over a selection (`.overtype`, N3 "Ngoại lệ gõ
/// đè vùng chọn"). Any other character is the input method's to type (N3); one left to the
/// app is recorded as an issue.
func leftToApp(_ route: KeyRoute, _ outcome: InPlaceComposer.Outcome,
               sourceLocation: SourceLocation = #_sourceLocation) -> Bool {
    guard !outcome.consumed else { return false }
    if outcome.kind == .overtype { return true }
    if case .character(let c) = route {
        Issue.record("N3: character \(String(Character(c)).debugDescription) left to the app in in-place mode",
                     sourceLocation: sourceLocation)
        return false
    }
    return true
}

/// Keys → composer → `ScriptedClient`. The app's text is every `insertText` and every key
/// left to the app, applied in order (D11 "Vì sao"). A key answers from that text, on time,
/// unless the test gives the text the app answered from, the caret at its end, as logged.
private struct LateSession {
    var engine = VietEngine(options: DauSettings.defaults.engineOptions)
    var composer = InPlaceComposer()
    let client = ScriptedClient()
    private(set) var text: [UInt16]
    private(set) var caret: Int
    var interval: TimeInterval = 0.1
    private(set) var now: TimeInterval = 0
    private(set) var kinds: [PerfLog.Kind] = []
    private(set) var last = InPlaceComposer.Outcome()
    /// Keys with more than one call of a kind (N3).
    private(set) var overCalls = 0

    init(_ text: String = "") {
        self.text = Array(text.utf16)
        caret = self.text.count
    }

    var appText: String { String(decoding: text, as: UTF16.self) }

    mutating func type(_ keys: String, answeredFrom late: String? = nil) {
        for route in routes(keys) { key(route, answeredFrom: late) }
    }

    mutating func key(_ route: KeyRoute, answeredFrom late: String? = nil) {
        now += interval
        let before = late.map { Array($0.utf16) } ?? Array(text[..<caret])
        client.answer = (before.count, String(decoding: before, as: UTF16.self))
        let (selections, reads, inserts) = (client.selections, client.reads, client.inserts.count)
        last = composer.handle(route, time: now, engine: &engine, client: client)
        if client.selections - selections > 1 + last.allowedExtraAsks || client.reads - reads > 1
            || client.inserts.count - inserts > 1 { overCalls += 1 }
        kinds.append(last.kind)
        for insert in client.inserts[inserts...] { apply(insert.text, at: insert.range) }
        if leftToApp(route, last) { applyKey(route) }
    }

    /// The app changes its text without the input method (autocorrect, smart dashes, ⌘A
    /// then typing), or a click IMK does not report moves the caret.
    mutating func appEdit(_ newText: String, caret newCaret: Int? = nil) {
        text = Array(newText.utf16)
        caret = newCaret ?? text.count
    }

    /// D11: every replacement ends at the caret the input method follows, which is the
    /// app's once it has applied everything.
    private mutating func apply(_ inserted: String, at range: NSRange) {
        let target = range.location == NSNotFound ? NSRange(location: caret, length: 0) : range
        guard target.location >= 0, target.location + target.length == caret else {
            Issue.record("\(inserted.debugDescription) at \(range.location),\(range.length) does not end at the caret \(caret)")
            return
        }
        let units = Array(inserted.utf16)
        text.replaceSubrange(target.location..<caret, with: units)
        caret = target.location + units.count
    }

    private mutating func applyKey(_ route: KeyRoute) {
        switch route {
        case .backspace where caret > 0:
            text.remove(at: caret - 1)
            caret -= 1
        case .endWord:
            apply("\n", at: NSRange(location: NSNotFound, length: 0))
        default:
            break
        }
    }
}

@Suite("In-place mode with an app that answers late (Chrome with a busy page)")
struct LateAnswerTests {
    /// Words that came out wrong in Chrome with a busy page (LogM6.md, LateAnswerFixes.md),
    /// with each late answer as logged: the text from before the latest edits (form a), or
    /// that text with the latest key inserted at the caret the page reported (Chromium's
    /// cache, form b). Each pair is keys, then the text the app answered them from (nil: on
    /// time).
    @Test("words that came out wrong in Chrome with a busy page, replayed with the logged answers: the text is right",
          arguments: [
              // One edit late at the first replacement of a word.
              ([("nguoiwf ban", nil), ("j", "người ba"), (" ", nil)], "người bạn "),
              ([("truwocs me", nil), ("e", "trước m"), ("ting ", nil)], "trước meeting "),
              ([("mooix ngay", nil), ("f", "mỗi nga"), (". ", nil)], "mỗi ngày. "),
              ([("phari vie", nil), ("e", "phải vi"), ("tjs ", nil)], "phải viết "),
              ([("meeting chie", nil), ("e", "meeting chi"), ("uf nay", nil)], "meeting chiều nay"),
              ([("Sa", nil), ("s", "S"), ("ng nay", nil)], "Sáng nay"),
              // The answer one behind the followed caret in Chromium's cache form.
              ([("gửi email hoi", nil), ("r", "gửi email hi"), (" veef", nil)], "gửi email hỏi về"),
              ([("project. Minh", nil), ("f", "project. Mih"), (" phari", nil)], "project. Mình phải"),
              ([("meeting chie", nil), ("e", "meeting che"), ("uf nay", nil)], "meeting chiều nay"),
              ([("daanx nhe", nil), ("s", "dẫn ne"), (". ", nil)], "dẫn nhé. "),
              ([("cuar dea", nil), ("d", "của da"), ("line ", nil)], "của deadline "),
              // A stale answer taken as the followed caret must not hide the next one.
              ([("tieesng Anh kho", nil), ("o", "tiếng Anh ko"), ("ng⌫g kho", nil), ("s", "tiếng Anh không ko"),
                (", ", nil)], "tiếng Anh không khó, "),
              // The D11 check of a word that stopped being Vietnamese, one edit late.
              ([("cuar dea", nil), ("d", "của de"), ("line ", nil)], "của deadline "),
              // The D20 read after ⌫ answered from before the ⌫.
              ([("nay. Hoc ⌫", nil), ("j", "nay. Hoc "), (" tieesng", nil)], "nay. Học tiếng"),
              // Answers behind the input method's own replacements.
              ([("caanf dduwo", nil), ("w", "cần đư"), ("jc luyeen", nil), ("j", "cần được luye"), (" ", nil)],
               "cần được luyện "),
          ] as [([(String, String?)], String)])
    func loggedWords(_ segments: [(String, String?)], _ expected: String) {
        var s = LateSession()
        for (keys, late) in segments { s.type(keys, answeredFrom: late) }
        #expect(s.appText == expected)
        #expect(!s.kinds.contains(.lateGuess))
        #expect(s.overCalls == 0)
    }

    /// Chrome, busy page, a person's fast pace (`docs/internal/research/LateAnswerFixes.md`
    /// 3.3, "đụơc"): at "o" the answer lacks "u" → "ư", which leaves the caret where it was,
    /// so the answer is the followed caret without being on time; at "j" it is three edits late.
    @Test("được: an answer at the followed caret that lacks a replacement leaving the caret in place is not on time")
    func caretNeutralLateAnswer() {
        var s = LateSession()
        s.type("Hoc ⌫j tieesng Anh khoong⌫g khos, chir caanf ")
        s.interval = 0.06
        s.type("dduw")
        s.type("owj", answeredFrom: "Học tiếng Anh không khó, chỉ cần đu")
        s.type("c ")
        #expect(s.appText == "Học tiếng Anh không khó, chỉ cần được ")
        #expect(s.overCalls == 0)
    }

    /// Chrome, busy page, a person's fast pace (`docs/internal/research/LateAnswerFixes.md`
    /// 3.3, "mọot"): the page stops after "Sáng nay " and Chromium's cache writes "m" and "o"
    /// at the caret the page reported. No answer was on time since the start of the document;
    /// the caret the D20 read anchored at the first key counts as one.
    @Test("busy page, start of the document: a late answer with no answer on time yet is proved from the anchor")
    func lateFromDocumentStart() {
        var s = LateSession()
        let gaps = [0.2, 0.03, 0.054, 0.066, 0.041, 0.056, 0.218, 0.103, 0.043, 0.062, 0.195, 0.049, 0.068, 0.05, 0.066, 0.1]
        let logged: [Int: String] = [2: "S", 12: "Sáng nay o", 13: "Sáng nay o"]
        for (index, (route, gap)) in zip(routes("Sasng nay mojot "), gaps).enumerated() {
            s.interval = gap
            s.key(route, answeredFrom: logged[index])
        }
        #expect(s.appText == "Sáng nay một ")
        #expect(s.overCalls == 0)
    }

    /// Chrome, busy page, 10 ms between keys (`docs/internal/research/LateAnswerFixes.md` 3.3,
    /// "Hếcj tieng"): the D20 read at "j" after "Hoc ⌫" answers after "Ho", too far behind to
    /// prove, and the next word's answers stay there. Anchoring at that answer would make
    /// "tieesng" replace the "o" of "Hoc"; not anchored, the next word is proved late.
    @Test("busy page, 10 ms: a D20 read in a burst far behind does not move the followed caret")
    func staleTypedWordReadInBurst() {
        var s = LateSession("chiều nay. ")
        s.interval = 0.017
        s.type("Hoc")
        s.interval = 0.058
        s.type(" ")
        s.interval = 0.01
        s.type("⌫")
        s.interval = 0.033
        s.type("j", answeredFrom: "chiều nay. H ")
        s.interval = 0.017
        s.type(" tiees", answeredFrom: "chiều nay. Ho")
        s.type("ng ")
        #expect(s.appText == "chiều nay. Hocj tiếng ")
        #expect(s.overCalls == 0)
    }

    /// VS Code, a new document, keys 10–20 ms apart (`docs/internal/history/LogM6.md`,
    /// "êhieuf"): at the second "e" the answer is 1 with the caret followed at 4. The text before
    /// it is "C" (the app applied the first key) or, in Chromium's cache form, "e" (the page
    /// applied none, the cache holds the latest key at caret 0).
    @Test("first word of an empty document, keys in a burst, the answer three keys behind: replaced at the followed caret",
          arguments: ["C", "e"])
    func firstWordOfEmptyDocument(_ answered: String) {
        var s = LateSession()
        s.interval = 0.01
        s.type("Chie")
        s.type("e", answeredFrom: answered)
        #expect(s.last.kind == .late)
        #expect(s.last.attempt?.followedCaret == 4)
        s.type("uf nay ")
        #expect(s.appText == "Chiều nay ")
        #expect(s.overCalls == 0)
    }

    /// The opposite case: with nothing of the app's text to compare, only keys in one burst
    /// count as an app that is late; after a pause a person may have clicked (a click IMK
    /// does not report, D11).
    @Test("first word typed in a burst, a pause, an unreported click to the start: the answer stands")
    func clickToStartAfterBurst() {
        var s = LateSession()
        s.interval = 0.01
        s.type("Chie")
        s.appEdit("Chie", caret: 0)
        s.interval = 0.5
        s.type("e")
        #expect(s.appText == "eChie")
        #expect(!s.kinds.contains(.late) && !s.kinds.contains(.lateGuess))
        #expect(s.overCalls == 0)
    }

    @Test("first replacement of a word, the answer one unit behind, not provable, the word not before it: replaced at the followed caret")
    func guessAtFirstReplacement() {
        var s = LateSession()
        s.type("nguoiwf ban")
        s.type("j", answeredFrom: "người xa")
        #expect(s.last.kind == .lateGuess)
        #expect(s.client.inserts.last?.text == "ạn")
        #expect(s.client.inserts.last?.range == NSRange(location: 7, length: 2))
        #expect(s.appText == "người bạn")
        #expect(s.overCalls == 0)
    }

    /// The app shortened the text before the word ("--" to "—"), so the whole word stands
    /// before its answer.
    @Test("first replacement of a word, the answer one unit behind with the whole word before it: replaced at the answer")
    func wholeWordBeforeAnswer() {
        var s = LateSession()
        s.type("a -- ")
        s.appEdit("a — ")
        s.type("vie")
        s.type("e")
        #expect(s.last.kind == .replace)
        #expect(s.client.inserts.last?.range == NSRange(location: 6, length: 1))
        #expect(s.appText == "a — viê")
        #expect(s.overCalls == 0)
    }

    @Test("held text, first replacement of a word in a burst, an answer that is no state of the held text: replaced at the held caret")
    func guessInHeldText() {
        var s = HeldTextComposerTests.Session.detected()
        s.type(" tiee", answers: [4: (2, "ab")])
        #expect(s.last.kind == .lateGuess)
        #expect(s.sent == "ê 2,1")
        #expect(s.overCalls == 0)
    }

    /// The app turns "--" into "—" (macOS smart dashes) when the next key comes: its text is
    /// one unit shorter than the text this composer typed, at a human pace or in a burst.
    @Test("text shortened by the app at a word boundary: the answer is believed, not taken for a late one",
          arguments: [0.1, 0.005])
    func shortenedByApp(_ interval: TimeInterval) {
        var s = LateSession()
        s.interval = interval
        s.type("a -- ")
        s.appEdit("a — ")
        s.type("vieetj ")
        #expect(s.appText == "a — việt ")
        #expect(!s.kinds.contains(.late) && !s.kinds.contains(.lateGuess))
        #expect(s.overCalls == 0)
    }
}

/// The D20 read after ⌫ (see `BackspaceThenMarkTests`) with a late answer
/// (`CursorTracker.prove`, D11 "App trả lời chậm").
@Suite("In-place mode: D20 after ⌫ with a late answer")
struct LateBackspaceMarkTests {
    /// Chrome, busy page, 10 ms between keys (`docs/internal/Compatibility.md` 5.2): the D20
    /// read at "j" answered 6 and 7 edits late in Chromium's cache form, the page's caret plus
    /// the space, the latest unit typed at the caret. It is proved back to the last answer
    /// on time (`LatenessBudget.editsSinceOnTimeAnswer`).
    @Test("busy page, keys in a burst: a D20 read after ⌫ in Chromium's cache form, 6 or 7 edits late, is proved — Hoc ⌫j → Học",
          arguments: [(6, "Chiều nay. "), (7, "Chiều nay ")])
    func farBehindInCacheForm(_ edits: Int, _ answered: String) {
        var s = LateSession()
        s.interval = 0.017
        s.type("Chieeuf nay. Hoc")
        s.interval = 0.055
        s.type(" ")
        s.interval = 0.017
        s.type("⌫")
        s.type("j", answeredFrom: answered)
        let check = s.last.typedWordReadProof
        #expect(check?.proof?.text != nil)
        #expect(check?.proof?.edits == edits)
        #expect(check?.proof?.form == .cache)
        s.type(" tieesng ")
        #expect(s.appText == "Chiều nay. Học tiếng ")
        #expect(s.overCalls == 0)
    }

    @Test("an app that changed the text at the followed caret (double space to a period): the D20 read takes its text as it is")
    func appTextChangedAtFollowedCaret() {
        var s = LateSession()
        s.type("Hoc  ")
        s.appEdit("Hoc. ")
        s.interval = 0.017
        s.type("⌫j")
        #expect(s.appText == "Hoc.j")
        #expect(s.last.typedWordReadProof?.proof?.text == nil)
        #expect(s.overCalls == 0)
    }

    /// "car" kept by a double key (D26), then autocorrected to "cả": the app's text is a
    /// text this composer had three edits ago (form a), which a D20 read must not take for
    /// a late answer however long since the last answer on time (D20 "Từ hệ thống vừa sửa").
    @Test("car autocorrected to cả, ⌫ r: not taken for a late answer, cả + r → car")
    func autocorrectNotTakenForLate() {
        var s = LateSession()
        s.type("Chieeuf nay carr ")
        s.appEdit("Chiều nay cả ")
        s.type("⌫r")
        #expect(s.appText == "Chiều nay car")
        #expect((s.last.typedWordReadProof?.editsSinceOnTimeAnswer ?? 0) > CursorTracker.LatenessBudget.humanPaceEdits)
        #expect(s.last.typedWordReadProof?.proof?.text == nil)
    }

    /// Chrome, busy page, 80 ± 30 ms (`docs/internal/Compatibility.md` 5.2): after ⌘Z ⌘⇧Z no
    /// caret is followed, and at "s" the page answers two keys behind, after " q". Without an
    /// anchor the answer stands and "q" becomes "á" ("áua").
    @Test("busy page, ⌘Z ⌘⇧Z, then a word answered two keys behind: anchored at the space, proved late — quá")
    func lateAfterUndoRedo() {
        var s = LateSession()
        s.type("Hoom nay trowif ddepj")
        s.key(.ignore)
        s.key(.ignore)
        s.type(" qua")
        s.type("s", answeredFrom: "Hôm nay trời đẹp q")
        #expect(s.last.kind == .late)
        s.type(" ")
        #expect(s.appText == "Hôm nay trời đẹp quá ")
        #expect(s.overCalls == 0)
    }

    /// ⌘Z that shortens the text, the space after it answered from before ⌘Z: the anchor is
    /// off by the units ⌘Z removed, and the word after it is read again as on a mismatch.
    @Test("undo that shortens the text, the space answered from before it: the word after it comes out right")
    func spaceAnsweredBeforeUndo() {
        var s = LateSession()
        s.type("Hoom nay ddepj")
        s.key(.ignore)
        s.appEdit("Hôm nay đ")  // the app's undo of the last replacement
        s.type(" ", answeredFrom: "Hôm nay đẹp")
        s.type("quas ")
        #expect(s.appText == "Hôm nay đ quá ")
        #expect(s.overCalls == 0)
    }

    /// ⌘A the input method never sees (Chrome's address bar), then the same word typed again:
    /// the app's text is the retyped word alone, which the edits since the last answer on
    /// time would also explain. Re-read, not taken for late (D11).
    @Test("text replaced unseen, the word typed again, ⌫ j: the app's answer stands — học")
    func retypedAfterUnseenSelectAll() {
        var s = LateSession()
        s.type("Toi hoc ")
        s.appEdit("")
        s.type("hoc ⌫j")
        #expect(s.appText == "học")
        #expect(s.last.typedWordReadProof?.proof?.text == nil)
        #expect(s.overCalls == 0)
    }
}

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
        s.client.answers = [NSRange(location: 5, length: 0), NSRange(location: 5, length: 0),
                            NSRange(location: 4, length: 0)]
        s.type("g", after: 0.04)
        #expect(s.last.backspaceWait?.applied == true)
        #expect(s.last.backspaceWait?.asks == 2)
        #expect(s.client.inserts.last?.text == "g")
        #expect(s.client.inserts.last?.range.location == NSNotFound)
    }

    /// 51 ms is past `InPlaceComposer.settleInterval`, a person's pace, and still within
    /// `backspaceWaitWindow`.
    @Test("Hoc ⌫j with j 51 ms after the ⌫: it waits for the ⌫, then marks the word — Học")
    func markKeyWaits() {
        var s = MoveKeyTests.Session()
        s.client.answers = [NSRange(location: 0, length: 0)]
        s.type("Hoc ", after: 0.04)
        s.key(.backspace, after: 0.04)
        s.client.text = "Hoc"
        s.client.answers = [NSRange(location: 4, length: 0), NSRange(location: 3, length: 0)]
        s.type("j", after: 0.051)
        #expect(s.last.backspaceWait?.applied == true)
        #expect(s.client.inserts.last?.text == "ọc")
        #expect(s.client.inserts.last?.range == NSRange(location: 1, length: 2))
    }
}

/// D11 "App trả lời chậm" in a burst (`LatenessBudget.editsInBurst`): an answer from before
/// every edit kept is stale however far behind, and the answer last proved late, with the
/// same text, needs no new proof.
@Suite("In-place mode: an app late by a whole burst of keys")
struct LateBurstTests {
    /// The `edit` sentence of `scripts/selftest/load/run.sh`, typed after "Sas".
    static let keys = "ng nay mojot nguoiwf banj guiwr email hoir veef deadline cuar project. Minhf phari vieetjs laji kees hoajch truwocs meeting chieeuf nay. Hoc ⌫j tieesng Anh khoong⌫g khos, chir caanf dduwowjc luyeenj ddeeuf mooix ngayf. Chaofzf banj, xem video treen YouTube huowsng daanx nhes. "
    static let expected = "Sáng nay một người bạn gửi email hỏi về deadline của project. Mình phải viết lại kế hoạch trước meeting chiều nay. Học tiếng Anh không khó, chỉ cần được luyện đều mỗi ngày. Chào bạn, xem video trên YouTube hướng dẫn nhé. "

    /// Chrome and VS Code with keys 1 ms apart (`docs/internal/Compatibility.md` 5.2, 5.3):
    /// every answer of the burst is the caret after "Sá", more than
    /// `CursorTracker.FollowedText.editLimit` edits behind by the end.
    @Test("1 ms, the same stale answer near the start of the document past editLimit edits: the text is right")
    func burstPastEditLimit() {
        var s = LateSession()
        s.type("Sas")
        s.interval = 0.001
        s.type(Self.keys, answeredFrom: "Sá")
        #expect(s.appText == Self.expected)
        #expect(s.composer.tracker.followed.editsRecorded > CursorTracker.FollowedText.editLimit)
        #expect(!s.kinds.contains(.mismatch))
        #expect(s.kinds.contains(.lateSame))
        #expect(s.overCalls == 0)
    }

    /// The answer moves between two stale states, so each key is proved anew until the
    /// edits that would prove it are past `editLimit`.
    @Test("1 ms, stale answers that move, past editLimit edits: taken as late unproved, the text is right")
    func movingAnswersPastEditLimit() {
        var s = LateSession()
        s.type("Sas")
        s.interval = 0.001
        var stale = "Sá"
        for route in routes(Self.keys) {
            let asked = s.client.selections
            s.key(route, answeredFrom: stale)
            if s.client.selections != asked { stale = stale == "Sá" ? "Sán" : "Sá" }
        }
        #expect(s.appText == Self.expected)
        #expect(s.kinds.contains(.late))
        #expect(s.kinds.contains(.lateBurst))
        #expect(!s.kinds.contains(.mismatch))
        #expect(s.overCalls == 0)
    }

    @Test("the same stale answer and text again in a burst: late without a new proof")
    func sameAnswerNotProvedAgain() {
        var s = LateSession("Chiều nay trời đẹp, ")
        s.type("m")
        let reads = s.client.reads
        s.interval = 0.001
        s.type("ojot nguoiwf banj ", answeredFrom: "Chiều nay trời đẹp, m")
        #expect(s.appText == "Chiều nay trời đẹp, một người bạn ")
        #expect(s.client.reads - reads == 5)
        #expect(s.kinds.filter { $0 == .late }.count == 1)
        #expect(s.kinds.filter { $0 == .lateSame }.count == 4)
        #expect(s.overCalls == 0)
    }

    @Test("the stale answer moves in a burst: proved again")
    func movedAnswerProvedAgain() {
        var s = LateSession("Chiều nay trời đẹp, ")
        s.type("m")
        let reads = s.client.reads
        s.interval = 0.001
        s.type("ojot nguoi", answeredFrom: "Chiều nay trời đẹp, m")
        s.type("wf banj ", answeredFrom: "Chiều nay trời đẹp, một")
        #expect(s.appText == "Chiều nay trời đẹp, một người bạn ")
        #expect(s.client.reads - reads == 5)
        #expect(s.kinds.filter { $0 == .late }.count == 2)
        #expect(s.kinds.filter { $0 == .lateSame }.count == 3)
        #expect(s.overCalls == 0)
    }

    /// A client holding only the word before the caret answers the same short position with
    /// other text at a later word (`HeldTextComposerTests`): the text read tells.
    @Test("the same stale answer with other text in a burst: proved again")
    func sameAnswerOtherTextProvedAgain() {
        var s = LateSession()
        s.type("Sas")
        s.interval = 0.001
        s.type("ng nay moj", answeredFrom: "Sá")
        #expect(s.last.kind == .late)
        s.type("o", answeredFrom: "Sá")
        #expect(s.last.kind == .lateSame)
        s.type("t nguoiw", answeredFrom: "Sa")
        #expect(s.last.kind == .late)
        #expect(s.last.attempt?.proofRebuilt != -1)
        s.type("f ", answeredFrom: "Sa")
        #expect(s.appText == "Sáng nay một người ")
        #expect(s.overCalls == 0)
    }

    /// The edits kept reach the answer, yet its text does not fit them: the app's text
    /// contradicts what the input method sent (a client that ignores the replacement range,
    /// D43), not a lack of history. The answer stands, as after a pause.
    @Test("in a burst, an answer the full history contradicts: inside a word, a mismatch as before",
          arguments: [0.01, 0.1])
    func contradictedInsideWord(_ interval: TimeInterval) {
        var s = LateSession()
        s.type("nguoiw")
        s.interval = interval
        s.type("f", answeredFrom: "a ")
        #expect(s.last.kind == .mismatch)
        #expect(s.appText == "ngươif")
        #expect(s.overCalls == 0)
    }

    @Test("in a burst, an answer the full history contradicts: at a word start, replaced at the answer as before")
    func contradictedAtWordStart() {
        var s = HeldTextComposerTests.Session()
        s.type("ban banj", answers: [0: (0, ""), 7: (2, "xa")])
        #expect(s.last.kind == .replace)
        #expect(s.sent == "ạn 0,2")
        #expect(s.overCalls == 0)
    }
}
