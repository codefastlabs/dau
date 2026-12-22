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

    @Test("a Return found in the text is remembered, and one that comes later does not undo it")
    func learnsWithheld() {
        var s = Setup().typed("Sunrise", "tooi ", seen: false)
        #expect(s.composer.wordEndDelivery == .withheld)
        s.key(.endWord)
        #expect(s.composer.wordEndDelivery == .withheld)
        s.type("program")
        s.doc.defaultAction(.endWord)
        s.type("tooi ")
        #expect(s.doc.text == "Sunrise\ntôi \nprogram\ntôi ")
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
        #expect(Self.asks("blooded", .withheld) == 4)
    }

    @Test("Vietnamese words ask no more in an app not known yet than in one that gives its Returns")
    func vietnameseAsksTheSame() {
        let text = "Hoom nay trowif ddepj quas tooi vaf cacs banj ddi hocj tieengs Vieetj "
        #expect(Self.asks(text, .unknown) == Self.asks(text, .given))
    }

    @Test("the caret not followed, D20 off: one ask per reset, also when the app gives no caret")
    func anchorsOncePerReset() {
        #expect(Self.asks("ban ", .unknown, addMarks: false) == 1)
        #expect(Self.asks("ban ←ban ", .withheld, addMarks: false) == 2)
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

    @Test("what one session learnt of an app starts the next one; a withheld key outlasts all else")
    func keptPerApp() {
        let deliveries = WordEndDeliveries()
        #expect(deliveries["dev.a"] == .unknown)
        deliveries.keep(.given, for: "dev.a")
        deliveries.keep(.unknown, for: "dev.a")
        #expect(deliveries["dev.a"] == .given)
        #expect(deliveries["dev.b"] == .unknown)
        deliveries.keep(.withheld, for: "dev.a")
        deliveries.keep(.given, for: "dev.a")
        #expect(deliveries["dev.a"] == .withheld)
    }

    @Test("an app with no bundle ID shares nothing with another one")
    func unknownAppIsNotKept() {
        let deliveries = WordEndDeliveries()
        deliveries.keep(.given, for: ClientActivation().app)
        #expect(deliveries[ClientActivation().app] == .unknown)
    }

    @Test("a session starts with what is known of its app, and tells what it learnt")
    func throughSession() {
        let host = FakeSessionHost()
        #expect(host.session.wordEndDelivery == .unknown)
        host.type("a⏎")
        #expect(host.session.wordEndDelivery == .given)
        host.session.activate(wordEndDelivery: .withheld)
        #expect(host.session.wordEndDelivery == .withheld)
    }
}
