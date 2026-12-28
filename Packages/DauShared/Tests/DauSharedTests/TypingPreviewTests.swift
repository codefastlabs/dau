import DauEngine
import Testing

@testable import DauShared

/// TypingPreview drives the engine as the input method does. The Settings samples
/// built on it are pinned in Apps/Dau/Tests.
@Suite("TypingPreview")
struct TypingPreviewTests {
    @Test("types a sentence and ends the last word")
    func sentence() {
        #expect(
            TypingPreview.type("tooi yeeu tieengs Vieetj", options: EngineOptions())
                == "tôi yêu tiếng Việt")
        // The final word boundary restores a foreign word (D4).
        #expect(TypingPreview.type("windows", options: EngineOptions()) == "windows")
    }

    @Test("seeds the engine from text already shown (D20)")
    func seeded() {
        #expect(TypingPreview.type("j", options: EngineOptions(), after: "hoc") == "học")
        // dep + j gives dẹp, not đẹp: no other transform is added (D20).
        #expect(TypingPreview.type("j", options: EngineOptions(), after: "dep") == "dẹp")
    }

    @Test("sentences start with a capital only when asked (D46)")
    func sentences() {
        let keys = "chaof banj, vui quas! windows, v.v. nhes"
        #expect(
            TypingPreview.type(keys, options: EngineOptions(), capitalizesSentences: true)
                == "Chào bạn, vui quá! Windows, v.v. nhé")
        #expect(
            TypingPreview.type(keys, options: EngineOptions())
                == "chào bạn, vui quá! windows, v.v. nhé")
    }

    @Test("TypingExample keeps keys, shown text and result")
    func example() {
        let e = TypingExample(keys: "j", after: "hoc", options: EngineOptions())
        #expect(e.displayed == "hoc" && e.keys == "j" && e.result == "học")
    }
}
