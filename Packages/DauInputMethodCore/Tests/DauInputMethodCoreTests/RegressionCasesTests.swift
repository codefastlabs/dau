import DauShared
import Foundation
import Testing

@testable import DauInputMethodCore

/// The cases `scripts/selftest/typing/regression.sh` types into real apps, typed here first into a
/// field that answers at once: a slip in the keys or the expected text shows before the Mac is taken.
@Suite("Regression cases: the expected text is what the keys give")
struct RegressionCasesTests {
    /// Cases with a shortcut, a selection or a second app need the real app.
    static let needsApp: Set<Character> = ["{", "⇱", "⇥", "⇄"]

    @Test(arguments: [
        ("regression-cases", DauSettings.TypingMethod.telex, 9),
        ("regression-cases-simple-telex", .simpleTelex, 5), ("regression-cases-vni", .vni, 5),
    ])
    func expectedText(_ file: String, _ method: DauSettings.TypingMethod, _ atLeast: Int) throws {
        let url = URL(filePath: #filePath)
            .appending(path: "../../../../../scripts/selftest/typing/\(file).tsv")
            .standardizedFileURL
        var settings = DauSettings.defaults
        settings.typingMethod = method
        var typed = 0
        for line in try String(contentsOf: url, encoding: .utf8).split(separator: "\n")
        where !line.hasPrefix("#") {
            let columns = line.split(separator: "\t", omittingEmptySubsequences: false)
                .map(String.init)
            let (id, keys) = (columns[0], columns[2])
            guard !keys.contains(where: Self.needsApp.contains) else { continue }
            let expected = columns[3].replacingOccurrences(of: "\\n", with: "\n")
            typed += 1
            // A Return the app gives the input method, and one it runs itself.
            for keys in Set([keys, keys.replacingOccurrences(of: "↩", with: "⏎")]) {
                let text = TypingCase(keys: keys, expected: nil).typed(settings).text
                #expect(text == expected, "\(id): \(keys)")
            }
        }
        #expect(typed >= atLeast)
    }
}
