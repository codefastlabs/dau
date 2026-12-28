import DauShared
import Foundation
import Testing

@testable import Dau

/// Pins every "keys → result" the Settings window shows (computed by the engine at run
/// time) and the shortcut parsing, so the window says what its labels claim (N5).
/// Expected values follow Vietnamese spelling and Decisions.md.
@Suite("Settings samples")
struct SettingsSamplesTests {
    static let allSettings: [DauSettings] = DauSettings.TypingMethod.allCases.flatMap { method in
        DauSettings.TonePlacement.allCases.flatMap { placement in
            [true, false].map {
                DauSettings(typingMethod: method, tonePlacement: placement, freeMarking: $0)
            }
        }
    }

    @Test("preview types the mockup sentence in every configuration", arguments: allSettings)
    func preview(_ settings: DauSettings) {
        let expected =
            settings.tonePlacement == .modern ? "hoà bình, tiếng Việt" : "hòa bình, tiếng Việt"
        #expect(SettingsSamples.preview(settings).result == expected)
    }

    @Test("preview keys follow the mockup for the default settings")
    func previewKeys() {
        #expect(SettingsSamples.preview(.defaults).keys == "hoaf binhf, tieengs Vieetj")
        #expect(
            SettingsSamples.preview(DauSettings(typingMethod: .vni)).keys
                == "hoa2 binh2, tie61ng Vie65t")
    }

    @Test("preview output is precomposed (D3)", arguments: allSettings)
    func previewIsNFC(_ settings: DauSettings) {
        #expect(
            !SettingsSamples.preview(settings).result.unicodeScalars.contains {
                (0x300...0x36F).contains($0.value)
            })
    }

    @Test(
        "restore: foreign words come back, Vietnamese stays (D4)",
        arguments: DauSettings.TypingMethod.allCases)
    func restore(_ method: DauSettings.TypingMethod) {
        #expect(
            SettingsSamples.restore(method).map(\.result) == [
                "Chúc bạn weekend vui vẻ", "Gặp nhau ở Sunrise nhé",
            ])
    }

    @Test(
        "Vietnamese wins, doubling keeps the original (D4, D26, D36)",
        arguments: DauSettings.TypingMethod.allCases)
    func winsAndKeep(_ method: DauSettings.TypingMethod) {
        let wins = SettingsSamples.vietnameseWins(method)
        let keep = SettingsSamples.keepOriginal(method)
        if method == .vni {
            #expect((wins.keys, wins.result) == ("lan2", "làn"))
            #expect((keep.keys, keep.result) == ("lan22", "lan2"))
        } else {
            #expect((wins.keys, wins.result) == ("car", "cả"))
            #expect((keep.keys, keep.result) == ("carr", "car"))
        }
    }

    @Test("hoc + nặng → học (D20)", arguments: DauSettings.TypingMethod.allCases)
    func addMarks(_ method: DauSettings.TypingMethod) {
        let example = SettingsSamples.addMarks(method)
        #expect(example.displayed == "hoc" && example.result == "học")
    }

    @Test("sentences get their capitals (D46)", arguments: DauSettings.TypingMethod.allCases)
    func capitalizeSentences(_ method: DauSettings.TypingMethod) {
        let example = SettingsSamples.capitalizeSentences(method)
        #expect(example.keys.lowercased() == example.keys)
        #expect(example.result == "Cảm ơn bạn. Hẹn gặp lại.")
    }
}
