/// The units Dấu typed at the caret since the app last answered (`selectedRange`) with the caret
/// Dấu follows, less those ⌫ took back: a word end the input method never saw stands among them
/// (`UnseenWordEnd`).
struct TypedSinceAnswer {
    private(set) var units: [UInt16] = []
    /// Where the units typed after the last answer or ⌫ begin.
    private var runStart = 0

    /// Those typed since the last answer, wherever its caret was, with no other edit since. The
    /// app may not have applied a ⌫ yet, so only these tell an answer on time from a late one
    /// (D11 "App trả lời chậm").
    var run: ArraySlice<UInt16> { units[runStart...] }

    mutating func append(_ text: String) { units += text.utf16 }

    mutating func clear() {
        units = []
        runStart = 0
    }

    /// The app answered. A caret elsewhere than followed leaves open what stands before it.
    mutating func answered(atFollowedCaret: Bool) {
        if atFollowedCaret { units = [] }
        runStart = units.count
    }

    /// ⌫ took back the last `count` units.
    mutating func backspace(_ count: Int) {
        units.removeLast(min(count, units.count))
        runStart = units.count
    }
}
