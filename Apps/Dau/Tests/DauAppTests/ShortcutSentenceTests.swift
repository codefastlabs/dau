import DauShared
import Foundation
import Testing

@testable import Dau

@MainActor
@Suite("Shortcut drawn as keycaps in onboarding sentences (N5)")
struct ShortcutSentenceTests {
    let control = InputSourceShortcut(keys: ["⌃", "Space"], globeKey: false)
    let marker = ShortcutSentence.marker

    @Test("the Done sentence splits around the keys, in English and Vietnamese")
    func doneSentence() throws {
        let english = ChooseDauLine.sentence(englishLayout: "U.S.")
        let parts = try #require(ShortcutSentence.parts(of: english))
        #expect(
            parts
                == ShortcutSentence.Parts(
                    before: "Choose Dấu from the Input menu, or press",
                    after: "to switch between Dấu and “U.S.”.",
                    spaceBefore: true, spaceAfter: true))
        #expect(
            ShortcutSentence.spoken(english, shortcut: control)
                == "Choose Dấu from the Input menu, or press ⌃Space to switch between Dấu and “U.S.”."
        )
        let key = "Choose Dấu from the Input menu, or press %@ to switch between Dấu and “%@”."
        let vietnamese = String(format: Catalog.text(key, "vi"), marker, "U.S.")
        let vi = try #require(ShortcutSentence.parts(of: vietnamese))
        #expect(vi.before == "Chọn Dấu trên menu nguồn đầu vào hoặc nhấn")
        #expect(vi.after == "để chuyển giữa Dấu và “U.S.”.")
        // No English layout name: the other sentence, same split.
        let general = try #require(
            ShortcutSentence.parts(of: ChooseDauLine.sentence(englishLayout: nil)))
        #expect(general.after == "to switch between Dấu and an English keyboard.")
        // No placeholder line about the shortcut anywhere (N5).
        #expect(!english.contains("("))
    }

    @Test("the step 3 hint keeps the comma against the keys")
    func notActiveSentence() throws {
        let english = TypingStep.notActiveSentence(dauInputSource: "Dấu – Vietnamese")
        let parts = try #require(ShortcutSentence.parts(of: english))
        #expect(
            parts.before
                == "Dấu isn’t the current input source: choose “Dấu – Vietnamese” from the Input menu or press"
        )
        #expect(parts.after == ", then try typing.")
        #expect(parts.spaceBefore && !parts.spaceAfter)
        let key =
            "Dấu isn’t the current input source: choose “%@” from the Input menu or press %@, then try typing."
        let vietnamese = String(format: Catalog.text(key, "vi"), "Dấu – Tiếng Việt", marker)
        let vi = try #require(ShortcutSentence.parts(of: vietnamese))
        #expect(
            vi.before
                == "Dấu chưa phải nguồn đầu vào đang dùng: chọn “Dấu – Tiếng Việt” trên menu nguồn đầu vào hoặc nhấn"
        )
        #expect(vi.after == "rồi gõ thử.")
        #expect(vi.spaceBefore && vi.spaceAfter)
        #expect(ShortcutSentence.words(vi.after) == ["rồi", "gõ", "thử."])
    }

    @Test("a sentence without the marker is not split")
    func noMarker() {
        #expect(ShortcutSentence.parts(of: "Choose Dấu from the Input menu.") == nil)
    }
}
