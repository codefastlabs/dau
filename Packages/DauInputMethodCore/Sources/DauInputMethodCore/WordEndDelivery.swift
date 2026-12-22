import os

/// Whether an app gives Return and Tab to the input method, learnt from its keys and text (D4
/// "Ranh giới từ không tới bộ gõ").
public enum WordEndDelivery: Equatable, Sendable {
    /// No Return or Tab came yet: one may have been withheld.
    case unknown
    /// One reached the input method, and none was found missing.
    case given
    /// One was found in the text that never reached the input method. Final: an app may give one
    /// of the two keys and withhold the other, or withhold both in one of its fields.
    case withheld

    /// A Return or Tab reached the input method.
    mutating func noteGiven() {
        if self == .unknown { self = .given }
    }
}

/// `WordEndDelivery` of each app, by bundle ID, for the life of the process, so that only the
/// first activation of an app starts without it.
public final class WordEndDeliveries: Sendable {
    private let known = OSAllocatedUnfairLock<[String: WordEndDelivery]>(initialState: [:])

    public init() {}

    /// An app never seen, or one with no bundle ID ("?", `ClientActivation.app`), is `.unknown`.
    public subscript(app: String) -> WordEndDelivery {
        known.withLock { $0[app] ?? .unknown }
    }

    /// Keeps what a session learnt. Another session of the app may have learnt more since.
    public func keep(_ learnt: WordEndDelivery, for app: String) {
        guard app != "?", learnt != .unknown else { return }
        known.withLock { apps in
            if apps[app] != .withheld { apps[app] = learnt }
        }
    }
}
