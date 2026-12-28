import Testing

@testable import DauShared

@Suite("TextBeforeWord: whether the next word starts a sentence (D46)")
struct TextBeforeWordTests {
    private static func starts(_ text: String, isWhole: Bool = false) -> Bool? {
        TextBeforeWord(text, isWhole: isWhole).startsSentence
    }

    @Test(
        "a sentence starts after . ! ? and a space, and on a new line",
        arguments: [
            "xong. ", "xong! ", "xong? ", "xong.  ", "xong.\u{A0}", "gì?! ", "gì...? ",
            "vui quá ! ",
            "xong.\n", "xong\n", "xong.\n\n", "xong\n  ", "xong\n\t", "1. ", "xong\n1. ",
            "nói: “xong.” ", "nói: \"xong!\" ", "xong. “", "xong. (", "xong\n\"", "TP. ",
        ])
    func start(_ text: String) {
        #expect(Self.starts(text, isWhole: true) == true)
        #expect(Self.starts("vậy là " + text) == true)
    }

    @Test(
        "no sentence starts in one, after an ellipsis, an abbreviation or a mark with no space",
        arguments: [
            "xong ", "xong, ", "xong: ", "xong; ", "xong", "xong.", "xong!", "xong.\"", "v.v. ",
            "U.S. ", "xong... ", "xong… ", "xong.... ", "(xong.) ", "xong\n- ", "xong (", "xong \"",
            "don'", "ha noi/", "3.", "xong 😀 ",
        ])
    func inside(_ text: String) {
        #expect(Self.starts(text, isWhole: true) == false)
        #expect(Self.starts("vậy là " + text) == false)
    }

    @Test("the start of a field starts a sentence; a text cut there does not tell")
    func startOfText() {
        for text in ["", " ", "“", " (", "  "] {
            #expect(Self.starts(text, isWhole: true) == true, "\(text)")
            #expect(Self.starts(text) == nil, "\(text)")
        }
        for text in [". ", ".” ", "v. "] {
            #expect(Self.starts(text) == nil, "\(text)")
        }
        #expect(Self.starts("! ") == true)
    }

    @Test("only the end is kept, and a text cut to its end is not whole")
    func limit() {
        var text = TextBeforeWord("", isWhole: true)
        text.append("xin".unicodeScalars)
        #expect(text.isWhole)
        text.append(String(repeating: " ", count: 20).unicodeScalars)
        #expect(text.end.count == 16)
        #expect(!text.isWhole)
        #expect(text.startsSentence == nil)
    }
}
