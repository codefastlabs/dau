/// Tells when a mouse button went down and no client told the input method of it, as in a page of
/// Chromium, which hands clicks to no input method (D11 "Cú bấm không báo"). The caret, and with it
/// the word being typed, may be anywhere after that.
public struct UnseenClick: Equatable {
    /// The clicks of the login session at the last key or click that reached this controller; nil
    /// before the first.
    private var known: UInt32?

    public init() {}

    /// A key reached the input method; `clicks`: how many the login session has had. True when some
    /// of them were not told since the key or click before it.
    public mutating func keyDown(clicks: UInt32) -> Bool {
        defer { known = clicks }
        return known.map { $0 != clicks } ?? false
    }

    /// A click reached the input method, which handles it itself.
    public mutating func clickTold(clicks: UInt32) { known = clicks }
}
