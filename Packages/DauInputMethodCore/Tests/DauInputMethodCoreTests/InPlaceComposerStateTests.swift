import Testing

@testable import DauInputMethodCore

/// `InPlaceComposerState.swift`: what one moment forgets is gone, so the keys after it give what
/// they give in a new session on the same text.
@Suite("InPlaceComposer: what is forgotten, and when")
struct InPlaceComposerStateTests {
    enum Moment: CaseIterable {
        case reset, activate, click

        func happens(in session: inout InPlaceSession) {
            switch self {
            case .reset: session.composer.reset(engine: &session.engine)
            case .activate: session.composer.activate()
            case .click: session.composer.noteEvent(at: session.doc.now)
            }
        }
    }

    /// Words a key before the moment could still act on: restored, with a double key, marked.
    static let words = ["goossens", "defender", "are", "windows", "tesst", "hocj", "Vieejt"]

    @Test("letters deleted before it are typed as in a new session", arguments: Moment.allCases)
    func lettersTypedAgain(after moment: Moment) {
        for word in Self.words {
            for deleted in 1...word.count {
                var session = InPlaceSession()
                session.type(word + " " + String(repeating: "⌫", count: deleted + 1))
                guard !session.engine.isComposing else { continue }
                moment.happens(in: &session)
                var new = InPlaceSession(session.doc.text)
                new.composer.activation = session.composer.activation
                let keys = word.suffix(deleted) + " "
                session.type(String(keys))
                new.type(String(keys))
                #expect(session.doc.text == new.doc.text, "\(word), \(deleted) ⌫")
            }
        }
    }
}
