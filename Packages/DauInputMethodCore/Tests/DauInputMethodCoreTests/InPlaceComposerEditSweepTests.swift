import Foundation
import Testing

@testable import DauInputMethodCore

/// Types every word of the English list through `InPlaceComposer`, then ⌫ back into it and the
/// deleted letters again (D20 "Gõ lại chữ vừa xoá"). `DictionarySweepTests` of DauEngine types
/// the same paths through a model of the composer.
///   DAU_DICT=1 swift test -Xswiftc -O --package-path Packages/DauInputMethodCore --filter EditSweep
@Suite("InPlaceComposer: English words edited with ⌫, the whole list")
struct InPlaceComposerEditSweepTests {
    static let enabled = ProcessInfo.processInfo.environment["DAU_DICT"] != nil
    static let list = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("build/word-lists/english-100k.txt")
    static let parts = 8

    @Test(
        "the word comes out as typed, in AppKit's own text view too", .enabled(if: enabled),
        arguments: 0..<parts, [false, true])
    func edited(part: Int, inAppKitText: Bool) throws {
        func typed(_ keys: String) -> String {
            var session = InPlaceSession()
            session.doc.isAppKitText = inAppKitText
            session.type(keys)
            return session.doc.text
        }
        try #require(
            FileManager.default.fileExists(atPath: Self.list.path),
            "\(Self.list.path) is absent; run scripts/research/external-tests/fetch-word-lists.sh")
        let words = try String(contentsOf: Self.list, encoding: .utf8).split(separator: "\n")
            .map(String.init)
            .filter { $0.count > 1 && $0.allSatisfy { $0.isASCII && $0.isLowercase } }
        var paths = 0
        var wrong: [String] = []
        for index in stride(from: part, to: words.count, by: Self.parts) {
            let word = words[index]
            guard typed(word + " ") == word + " " else { continue }
            for deleted in 1..<word.count {
                let keys =
                    word + " " + String(repeating: "⌫", count: deleted + 1)
                    + word.suffix(deleted) + " "
                paths += 1
                let text = typed(keys)
                // D20 "Từ D4 vừa khôi phục sau gõ đúp": the last key acts on the remembered
                // composition, as if the Space and its ⌫ were never typed.
                let remembered = deleted == 1 ? typed(word + "⌫" + word.suffix(1) + " ") : nil
                if text != word + " " && text != remembered { wrong.append("\(keys)→ \(text)") }
            }
        }
        #expect(paths > 70_000, "the list is short")
        #expect(wrong.isEmpty, "\(wrong.count) of \(paths) paths: \(wrong.prefix(20))")
    }
}
