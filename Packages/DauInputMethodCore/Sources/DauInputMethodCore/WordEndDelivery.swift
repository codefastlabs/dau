import os

/// Whether an app gives Return and Tab to the input method, learnt from its keys and text (D4
/// "Ranh giới từ không tới bộ gõ").
public enum WordEndDelivery: Equatable, Sendable {
    /// No Return or Tab came yet: one may have been withheld.
    case unknown
    /// One reached the input method, and none was found missing.
    case given
    /// One was found in the text that never reached the input method; `givenSince` reached it
    /// after that. An app may give one of the two keys and withhold the other, so one given key
    /// proves nothing here.
    case withheld(givenSince: Int)

    /// Keys given in a row after which whitespace taken for a withheld one is held to have been
    /// something else: the app typed a space itself, or moved the caret past one.
    static let givenAgainLimit = 3

    /// A Return or Tab reached the input method.
    mutating func noteGiven() {
        switch self {
        case .unknown, .given:
            self = .given
        case .withheld(let givenSince):
            self =
                givenSince + 1 >= Self.givenAgainLimit
                ? .given : .withheld(givenSince: givenSince + 1)
        }
    }

    /// The text shows one that never reached the input method.
    mutating func noteWithheld() { self = .withheld(givenSince: 0) }
}

/// `WordEndDelivery` of each app (`ClientActivation.memoryKey`) for the life of the process, so
/// that only the first activation of an app starts without it.
public final class WordEndDeliveries: Sendable {
    private let known = OSAllocatedUnfairLock<[String: WordEndDelivery]>(initialState: [:])

    public init() {}

    /// `.unknown` for an app never seen, or not known (nil).
    public subscript(app: String?) -> WordEndDelivery {
        guard let app else { return .unknown }
        return known.withLock { $0[app] ?? .unknown }
    }

    /// Keeps what a session of the app, which began with what was known, knows at its end.
    public func keep(_ learnt: WordEndDelivery, for app: String?) {
        guard let app, learnt != .unknown else { return }
        known.withLock { $0[app] = learnt }
    }
}
