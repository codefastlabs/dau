import DauShared
import Foundation
import Testing

@testable import Dau

@Suite("Onboarding try-it hint")
struct TryItSampleTests {
    @Test(
        "the hint's keys type the mockup sentence (N5)",
        arguments: DauSettings.TypingMethod.allCases)
    func tryIt(_ method: DauSettings.TypingMethod) {
        #expect(SettingsSamples.tryIt(method).result == "tôi yêu tiếng Việt")
    }

    @Test(
        "the tone-fix hint removes and changes the tone as it says (N5)",
        arguments: DauSettings.TypingMethod.allCases)
    func toneFix(_ method: DauSettings.TypingMethod) {
        let fix = SettingsSamples.toneFix(method)
        #expect(
            TypingExample(keys: fix.typed, options: DauSettings(typingMethod: method).engineOptions)
                .result == "toán")
        #expect(fix.removed.result == "toan")
        #expect(fix.changed.result == "toàn")
    }
}
