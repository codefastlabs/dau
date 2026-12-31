import DauEngine
import DauShared
import Foundation
import Testing

@testable import DauInputMethodCore

/// D4 "Ranh giới từ không tới bộ gõ": which keys ask the app whether it withheld a Return.
@Suite("Asking whether the app withheld a Return or Tab (D4, N3)")
struct WordEndDeliveryTests {
    /// Words whose engine state differs at the unseen Return: with and without marks, only
    /// consonants, past valid (D30), past the longest syllable (D33), and none asked about yet.
    static let before = [
        "Xin d", "t", "nh", "ban", "cha", "tie", "qu", "w", "tooi", "Quans Sunrise", "windows",
        "program", "management",
    ]
    static let after = [
        "windows ", "worry ", "was ", "w ", "uw ", "ow ", "Raats ", "tooi ", "ddi ", "eng ", "vaf ",
        "[ng ", "[ ", "] ", "fan ", "bag ", "xin ", "management ", "window←",
    ]

    struct Setup: Sendable, CustomTestStringConvertible {
        var method = DauSettings.TypingMethod.telex
        var addMarks = true
        var advanced = DauSettings.Advanced.off
        var interval: TimeInterval = 0.08
        var testDescription: String { "\(method), D20 \(addMarks), \(advanced), \(interval) s" }

        /// `keys`, given in Telex, in the typing method of this setup.
        func keys(_ telex: String) -> String {
            guard method == .vni else { return telex }
            return [
                ("Raats", "Ra61t"), ("tooi", "to6i"), ("ddi", "d9i"), ("vaf", "va2"),
                ("Quans", "Qua1n"), ("uw", "u7"), ("ow", "o7"),
            ].reduce(telex) { $0.replacingOccurrences(of: $1.0, with: $1.1) }
        }

        /// Types `before`, a Return the input method sees or not, then `after`.
        func typed(_ before: String, _ after: String, seen: Bool) -> InPlaceSession {
            var settings = DauSettings.defaults
            settings.typingMethod = method
            settings.advanced = advanced
            settings.addMarksToTypedWords = addMarks
            var s = InPlaceSession(settings: settings)
            s.interval = interval
            s.type(keys(before))
            if seen { s.key(.endWord) } else { s.doc.defaultAction(.endWord) }
            s.type(keys(after))
            return s
        }
    }

    @Test(
        "a Return the app withheld leaves the same text as one it gave",
        arguments: [
            Setup(), Setup(interval: 0.02), Setup(addMarks: false),
            Setup(addMarks: false, interval: 0.02), Setup(method: .vni),
            Setup(method: .simpleTelex), Setup(advanced: .consonantShortcuts),
        ])
    func sameTextAsGivenReturn(_ setup: Setup) {
        for before in Self.before {
            for after in Self.after {
                let withheld = setup.typed(before, after, seen: false)
                let given = setup.typed(before, after, seen: true)
                #expect(withheld.doc.text == given.doc.text, "\(before)|\(after)")
                #expect(withheld.overCalls == 0, "\(before)|\(after)")
            }
        }
    }

    @Test(
        "a withheld Return that goes on with a comment or a list ends the word before it",
        arguments: ["// ", "- ", "> ", "2. "], [0, 4])
    func withheldReturnWithLineStart(_ lineStart: String, _ indent: Int) {
        for setup in [Setup(), Setup(addMarks: false), Setup(interval: 0.02)] {
            for delivery in [WordEndDelivery.unknown, .withheld(givenSince: 0)] {
                for keys in [
                    "program⇥tooi ", "Sunrise⇥w ", "Quans Sunrise⇥Raats ngon ", "ddi⇥ddi ",
                    "eng⇥anh⇥quas ", "Sunrise⇥⇥tooi ", "management⇥tooi↵ddi ",
                ] {
                    let (seen, withheld, over) = Self.seenAndWithheld(
                        keys, setup: setup, delivery: delivery, indent: indent,
                        lineStart: lineStart)
                    #expect(withheld == seen, "\(keys)")
                    #expect(over == 0, "\(keys)")
                }
            }
        }
    }

    @Test(
        "⌫ in a word near a withheld Return leaves the text a given one does",
        arguments: [
            "address↵xin⌫d↵ddi ", "Sunrise↵b⌫ban, ", "Sunrise↵⌫ ban ", "windows↵d⌫hoaf ",
            "vaf↵nh⌫h↵ddi ", "law↵n⌫nh↵ddi ", "law↵nh⌫⌫nh↵ddi ", "nh↵qu⌫uas ", "ban↵nh⌫w ",
            "law↵n⌫n ddi ", "dda↵n⌫⌫n ddi ", "dda↵n⌫⌫nh ddi ", "mwoif↵⌫d ddi ",
            // ⌫ over the Return after a key that went on a restored word (D20).
            "defender ⌫⌫⌫e↵⌫ ddi ", "nhaamff ⌫⌫f↵⌫ ", "are ⌫⌫⌫r↵⌫ ", "are ⌫⌫⌫r↵⌫↵ddi ",
            "too⌫oi↵ddi ", "eng↵e⌫w↵b⌫ban, ddi ",
            // ⌫ past the start of the line, then on in the word before it.
            "program uw⌫⌫uw↵ddi ", "ban vaf⌫⌫⌫anh↵quas ",
        ], [true, false])
    func backspaceNearWithheldReturn(_ keys: String, _ addMarks: Bool) {
        for interval in [0.02, 0.08] {
            for delivery in [WordEndDelivery.unknown, .withheld(givenSince: 0)] {
                let (seen, withheld, over) = Self.seenAndWithheld(
                    keys, setup: Setup(addMarks: addMarks, interval: interval), delivery: delivery)
                #expect(withheld == seen)
                #expect(over == 0)
            }
        }
    }

    @Test("D20 off, ⌫ past what Dấu typed: the next character asks where the caret is")
    func backspacePastTypedText() {
        var s = InPlaceSession("xin chao ")
        s.composer.addMarksEnabled = false
        s.interval = 0.08
        s.type("vaf⌫⌫⌫a")
        s.interval = 0.02
        s.type("nh")
        s.doc.defaultAction(.endWord)
        s.type("quas ")
        #expect(s.doc.text == "xin chaoanh\nquá ")
        #expect(s.overCalls == 0)
    }

    @Test("D20 off, ⌫ not applied yet when the next key comes: its caret is not followed")
    func lateBackspacePastTypedText() {
        for interval in [0.02, 0.08] {
            var s = LateSession("mot hai")
            s.composer.addMarksEnabled = false
            s.interval = interval
            s.type("ddi⌫⌫⌫")
            #expect(s.appText == "mot ha")
            if interval < InPlaceComposer.settleInterval {
                s.type("d", answeredFrom: "mot hai")
            } else {
                s.type("d")
            }
            s.type("di ")
            #expect(s.appText == "mot hađi ")
        }
    }

    @Test("where Return is given, ⌫ over a space the app put after the word replaces nothing")
    func spaceOfTheApp() {
        var s = InPlaceSession()
        s.composer.wordEndDelivery = .given
        s.type("with")
        s.doc.defaultAction(.character(" "))
        let calls = s.doc.calls.count
        s.type("⌫")
        #expect(s.doc.text == "ưith")
        #expect(!s.doc.calls[calls...].contains { if case .insert = $0 { true } else { false } })
    }

    @Test("⌫ asks once in a word, and outside one only where Return may be kept (N3)")
    func backspaceAsks() {
        for delivery in [WordEndDelivery.unknown, .given, .withheld(givenSince: 0)] {
            let outside = delivery == .given ? 0 : 1
            for (keys, asks) in [
                ("Sunrise", 1), ("Vieetj", 1), ("ban", 1), ("ban ", outside),
                ("ban  ⌫", outside),
            ] {
                var s = InPlaceSession()
                s.composer.wordEndDelivery = delivery
                s.interval = 0.08
                s.type(keys)
                let calls = s.doc.calls.count
                s.type("⌫")
                #expect(
                    Array(s.doc.calls[calls...]) == Array(repeating: .selectedRange, count: asks),
                    "\(keys), \(delivery)")
            }
        }
    }

    @Test("the caret a withheld Return and a ⌫ leave where it was is no reason to wait")
    func noWaitAfterReturnAndBackspace() {
        var s = InPlaceSession()
        s.composer.wordEndDelivery = .withheld(givenSince: 0)
        s.interval = 0.08
        s.type("address")
        s.doc.defaultAction(.endWord)
        s.type("x⌫w")
        #expect(s.doc.text == "address\nư")
        #expect(s.waits.last == .some(nil))
        #expect(s.overCalls == 0)
    }

    @Test("a Return found in the text is remembered, and one that comes later does not undo it")
    func learnsWithheld() {
        var s = Setup().typed("Sunrise", "tooi ", seen: false)
        #expect(s.composer.wordEndDelivery == .withheld(givenSince: 0))
        s.key(.endWord)
        #expect(s.composer.wordEndDelivery == .withheld(givenSince: 1))
        s.type("program")
        s.doc.defaultAction(.endWord)
        s.type("tooi ")
        #expect(s.doc.text == "Sunrise\ntôi \nprogram\ntôi ")
    }

    @Test("whitespace taken for a withheld Return stops the asking for three given ones only")
    func mistakenWithheldIsUndone() {
        var s = InPlaceSession()
        s.type("a⏎Sunrise")
        s.doc.endWordText = " "  // the app puts in a space of its own
        s.doc.defaultAction(.endWord)
        s.type(" ")
        #expect(s.composer.wordEndDelivery == .withheld(givenSince: 0))
        s.type("⏎⏎")
        #expect(s.composer.wordEndDelivery == .withheld(givenSince: 2))
        s.type("⏎")
        #expect(s.composer.wordEndDelivery == .given)
    }

    @Test(
        "Returns withheld one after the other, no key asking in between, end each their own word",
        arguments: [0.02, 0.08], [true, false])
    func severalWithheldReturns(interval: TimeInterval, addMarks: Bool) {
        let setup = Setup(addMarks: addMarks, interval: interval)
        for first in ["anh", "em", "nh", "cha", "xin", "t", "eng", "Sunrise", "program"] {
            for second in ["anh", "em", "nh", "t", "hai", "eng", "management"] {
                for after in ["quas ", "Raats ", "windows ", "w ", "tooi ", "ddi "] {
                    var texts: [String] = []
                    for seen in [true, false] {
                        var s = InPlaceSession()
                        s.composer.addMarksEnabled = setup.addMarks
                        s.interval = setup.interval
                        for word in [first, second] {
                            s.type(word)
                            if seen { s.key(.endWord) } else { s.doc.defaultAction(.endWord) }
                        }
                        s.type(after)
                        #expect(s.overCalls == 0, "\(first)|\(second)|\(after)")
                        texts.append(s.doc.text)
                    }
                    #expect(texts[0] == texts[1], "\(first)|\(second)|\(after)")
                }
            }
        }
    }

    @Test(
        "a Return withheld in the first word after a shortcut, where the caret is not certain yet",
        arguments: [true, false], [WordEndDelivery.unknown, .given])
    func withheldAfterShortcut(addMarks: Bool, delivery: WordEndDelivery) {
        for (first, after, expected) in [
            ("tooi", "eng ", "tôi\neng "), ("tooi", "tooi ", "tôi\ntôi "),
            ("program", "eng ", "program\neng "),
        ] {
            var s = InPlaceSession()
            s.composer.addMarksEnabled = addMarks
            s.composer.wordEndDelivery = delivery
            s.key(.ignore)  // ⌘S
            s.type(first)
            s.doc.defaultAction(.endWord)
            s.type(after)
            #expect(s.doc.text == expected, "\(first)|\(after)")
            #expect(s.overCalls == 0, "\(first)|\(after)")
        }
    }

    @Test(
        "a withheld Return no key asked about, in a word ended since, does not hide the next one",
        arguments: [0.02, 0.08], [true, false])
    func withheldReturnMissedBefore(interval: TimeInterval, addMarks: Bool) {
        for (line, after) in [
            ("eng windows", "xin "), ("t eng", "w "), ("ban ban", "xin "), ("xin address", "too "),
            ("d,windows", "xin "), ("nay program", "uw "),
            ("program", "uw "),  // one read does not reach the first word's start
        ] {
            var texts: [String] = []
            for seen in [true, false] {
                var s = InPlaceSession()
                s.composer.addMarksEnabled = addMarks
                s.interval = interval
                for part in [line == "program" ? line : "management", line] {
                    s.type(part)
                    if seen { s.key(.endWord) } else { s.doc.defaultAction(.endWord) }
                }
                s.type(after)
                #expect(s.overCalls == 0, "\(line)|\(after)")
                texts.append(s.doc.text)
            }
            #expect(texts[0] == texts[1], "\(line)|\(after)")
        }
    }

    /// Types `keys` twice, `↵` a Return the input method sees and one it does not; both texts.
    /// `⇥`: the same Return with `indent` spaces, then `lineStart`, put in after the newline.
    private static func seenAndWithheld(
        _ keys: String, setup: Setup, delivery: WordEndDelivery = .unknown, indent: Int = 0,
        lineStart: String = ""
    ) -> (seen: String, withheld: String, overCalls: Int) {
        var texts: [String] = []
        var over = 0
        for seen in [true, false] {
            var s = InPlaceSession()
            s.composer.addMarksEnabled = setup.addMarks
            s.composer.wordEndDelivery = delivery
            s.interval = setup.interval
            for key in keys {
                guard key != "⌘" else {
                    s.key(.ignore)
                    continue
                }
                guard key == "↵" || key == "⇥" else {
                    s.type(String(key))
                    continue
                }
                s.doc.endWordText =
                    key == "⇥"
                    ? "\n" + String(repeating: " ", count: indent) + lineStart : "\n"
                if seen { s.key(.endWord) } else { s.doc.defaultAction(.endWord) }
                s.doc.endWordText = "\n"
            }
            over += s.overCalls
            texts.append(s.doc.text)
        }
        return (texts[0], texts[1], over)
    }

    @Test(
        "a Return given right after a withheld one: each ends its own word",
        arguments: [0.02, 0.08], [true, false])
    func givenAfterWithheld(interval: TimeInterval, addMarks: Bool) {
        let setup = Setup(addMarks: addMarks, interval: interval)
        for keys in ["tooi↵anh⏎", "vaf↵em⏎", "ddi↵nha⏎", "Sunrise↵anh⏎", "too↵windows⏎"]
            .flatMap({ [$0, "⌘" + $0] })
        {
            for delivery in [WordEndDelivery.unknown, .given] {
                let r = Self.seenAndWithheld(keys, setup: setup, delivery: delivery)
                #expect(r.withheld == r.seen, "\(keys) \(delivery)")
                #expect(r.overCalls == 0, "\(keys) \(delivery)")
            }
        }
    }

    /// "tooi" and "anh" both end as shown.
    @Test(
        "a word end found at a Return that changes no text: no empty insertion",
        arguments: [true, false])
    func wordEndWithoutChange(addMarks: Bool) {
        var s = InPlaceSession()
        s.composer.addMarksEnabled = addMarks
        s.type("tooi")
        s.doc.defaultAction(.endWord)
        s.type("anh")
        let before = s.doc.calls.count
        s.key(.endWord)
        #expect(s.doc.text == "tôi\nanh\n")
        #expect(s.kinds.last == .unseenWordEnd)
        #expect(!s.doc.calls[before...].contains { if case .insert = $0 { true } else { false } })
    }

    /// The last "w" gives the "ww" already shown. A key left to the app is an issue of its own
    /// (`InPlaceSession`).
    @Test("a word end found at a character that changes no text: the key is consumed")
    func characterWithoutChange() {
        let r = Self.seenAndWithheld("xin↵www ", setup: Setup(), delivery: .given)
        #expect(r.withheld == r.seen)
        #expect(r.overCalls == 0)
    }

    @Test(
        "the first word after punctuation or a space, where no read placed the caret",
        arguments: [0.02, 0.08], [true, false])
    func afterPunctuation(interval: TimeInterval, addMarks: Bool) {
        let setup = Setup(addMarks: addMarks, interval: interval)
        for keys in ["- xin↵xin ", "(xin↵xin ", " xin↵xin ", "- ban↵windows ", "- tooi↵anh↵quas "] {
            let r = Self.seenAndWithheld(keys, setup: setup)
            #expect(r.withheld == r.seen, "\(keys)")
            #expect(r.overCalls == 0, "\(keys)")
        }
    }

    @Test(
        "a withheld Return that also indents the line, up to the longest read",
        arguments: [4, 16, 40, UnseenWordEnd.unseenLimit - 1], [true, false])
    func withheldReturnIndents(indent: Int, addMarks: Bool) {
        let setup = Setup(addMarks: addMarks)
        for keys in ["cha⇥w ", "ban⇥worry ", "Sunrise⇥tooi ", "Sunrise⇥anh⏎", "program⇥tooi "] {
            let r = Self.seenAndWithheld(keys, setup: setup, indent: indent)
            #expect(r.withheld == r.seen, "\(keys)")
            #expect(r.overCalls == 0, "\(keys)")
        }
    }

    @Test(
        "an indentation so deep that the read starts inside the word before it",
        arguments: [true, false])
    func readStartsInsideWord(addMarks: Bool) {
        let setup = Setup(addMarks: addMarks)
        let indent = InPlaceComposer.readLength + UnseenWordEnd.unseenLimit - 3
        for keys in ["cha⇥w ", "ban⇥worry ", "nha⇥uw "] {
            let r = Self.seenAndWithheld(keys, setup: setup, indent: indent)
            #expect(r.withheld == r.seen, "\(keys)")
            #expect(r.overCalls == 0, "\(keys)")
        }
    }

    @Test(
        "an app that has not applied the last ⌫ yet: its text shows no withheld Return",
        arguments: [0.02, 0.03], 1...6)
    func lateAppIsNotWithholding(interval: TimeInterval, keysBehind: Int) {
        for keys in ["a a⌫⌫⌫aa ", "xin a an⌫⌫⌫⌫as ", "ba ba⌫⌫⌫⌫⌫as ", "a a⌫⌫a⌫as "] {
            var texts: [String] = []
            for delivery in [WordEndDelivery.given, .unknown] {
                var s = LateSession()
                s.composer.wordEndDelivery = delivery
                s.interval = interval
                var applied = [""]
                for key in keys {
                    s.type(
                        String(key), answeredFrom: applied[max(0, applied.count - 1 - keysBehind)])
                    applied.append(s.appText)
                }
                #expect(s.overCalls == 0, "\(keys)")
                texts.append(s.appText)
            }
            #expect(texts[0] == texts[1], "\(keys)")
        }
    }

    @Test("a Return that reaches the input method is remembered until the next activation")
    func learnsGiven() {
        var s = InPlaceSession()
        s.type("ban ")
        #expect(s.composer.wordEndDelivery == .unknown)
        s.key(.endWord)
        #expect(s.composer.wordEndDelivery == .given)
        s.composer.activate()
        #expect(s.composer.wordEndDelivery == .unknown)
    }

    /// `selectedRange` calls while typing `text`, the probes of the field left out.
    static func asks(
        _ text: String, _ delivery: WordEndDelivery, addMarks: Bool = true
    ) -> Int {
        var s = InPlaceSession()
        s.composer.addMarksEnabled = addMarks
        s.composer.wordEndDelivery = delivery
        s.type(text)
        #expect(s.overCalls == 0)
        return s.selectionCounts.reduce(0, +)
    }

    @Test("an app that gives its Returns is not asked about a word that may have begun unseen")
    func givenAsksNothingMore() {
        // The D20 read at "b" and the one check of a word past valid (D11) at the first "o".
        #expect(Self.asks("blooded", .given) == 2)
        // The second "o" would mark a new word "oo", and the last "d" a new word "ded".
        #expect(Self.asks("blooded", .unknown) == 4)
        #expect(Self.asks("blooded", .withheld(givenSince: 0)) == 4)
    }

    @Test("Vietnamese words ask no more in an app not known yet than in one that gives its Returns")
    func vietnameseAsksTheSame() {
        let text = "Hoom nay trowif ddepj quas tooi vaf cacs banj ddi hocj tieengs Vieetj "
        #expect(Self.asks(text, .unknown) == Self.asks(text, .given))
    }

    @Test("the caret not followed, D20 off: one ask per reset, also when the app gives no caret")
    func anchorsOncePerReset() {
        #expect(Self.asks("ban ", .unknown, addMarks: false) == 1)
        #expect(Self.asks("ban ←ban ", .withheld(givenSince: 0), addMarks: false) == 2)
        let client = OddClient(selection: NSRange(location: NSNotFound, length: 0))
        var composer = InPlaceComposer()
        composer.addMarksEnabled = false
        var engine = VietEngine()
        for (index, key) in "bic bic".unicodeScalars.enumerated() {
            _ = composer.handle(
                .character(key), time: Double(index), engine: &engine, client: client)
        }
        #expect(client.selectedRangeCalls == 1)
    }

    // MARK: WordEndDeliveries

    @Test("what one session learnt of an app starts the next one")
    func keptPerApp() {
        let deliveries = WordEndDeliveries()
        #expect(deliveries["dev.a"] == .unknown)
        deliveries.keep(.withheld(givenSince: 1), for: "dev.a")
        deliveries.keep(.unknown, for: "dev.a")
        #expect(deliveries["dev.a"] == .withheld(givenSince: 1))
        #expect(deliveries["dev.b"] == .unknown)
        deliveries.keep(.given, for: "dev.a")
        #expect(deliveries["dev.a"] == .given)
    }

    @Test("an app not known shares nothing, and one only guessed nothing with the same app itself")
    func guessedAppIsKeptApart() {
        let deliveries = WordEndDeliveries()
        deliveries.keep(.given, for: ClientActivation().memoryKey)
        #expect(deliveries[ClientActivation().memoryKey] == .unknown)
        var itself = ClientActivation()
        itself.activate(clientBundleID: { "dev.a" }, frontmost: { nil })
        var guessed = ClientActivation()
        guessed.activate(clientBundleID: { nil }, frontmost: { "dev.a" })
        deliveries.keep(.given, for: guessed.memoryKey)
        #expect(deliveries[guessed.memoryKey] == .given)
        #expect(deliveries[itself.memoryKey] == .unknown)
    }

    @Test("a session starts with what is known of its app, and tells what it learnt")
    func throughSession() {
        let host = FakeSessionHost()
        #expect(host.session.wordEndDelivery == .unknown)
        host.type("a⏎")
        #expect(host.session.wordEndDelivery == .given)
        host.session.activate(wordEndDelivery: .withheld(givenSince: 0))
        #expect(host.session.wordEndDelivery == .withheld(givenSince: 0))
    }
}
