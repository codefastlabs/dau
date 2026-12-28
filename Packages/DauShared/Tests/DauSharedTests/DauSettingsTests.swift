import DauEngine
import Foundation
import Testing

@testable import DauShared

@Suite("DauSettings")
struct DauSettingsTests {
    @Test("the shipped defaults (D15)")
    func defaultsAreTheShippedOnes() {
        let s = DauSettings.defaults
        #expect(s.typingMethod == .telex)
        #expect(s.tonePlacement == .modern)
        #expect(s.freeMarking)
        #expect(s.autoRestore)
        #expect(s.addMarksToTypedWords)
        #expect(!s.capitalizeSentences)
        #expect(s.advanced == .off)
        #expect(!s.consonantShortcuts)
        #expect(!s.allowZFWJ)
        #expect(s.appRules.isEmpty)
    }

    @Test("defaults map to the engine's D15 defaults")
    func defaultsMatchEngine() {
        #expect(DauSettings.defaults.engineOptions == EngineOptions())
    }

    @Test("every setting reaches EngineOptions")
    func engineMapping() {
        let s = DauSettings(
            typingMethod: .vni, tonePlacement: .classic, freeMarking: false,
            autoRestore: false, advanced: .allowZFWJ)
        #expect(
            s.engineOptions
                == EngineOptions(
                    inputMethod: .vni, tonePlacement: .classic, freeMarking: false,
                    autoRestore: false, advanced: .allowZFWJ))
        #expect(DauSettings(typingMethod: .simpleTelex).engineOptions.inputMethod == .simpleTelex)
        #expect(
            DauSettings(advanced: .consonantShortcuts).engineOptions.advanced == .consonantShortcuts
        )
    }

    @Test("turning one advanced option on turns the other off (D22)")
    func advancedOptionsExclude() {
        var s = DauSettings.defaults
        s.consonantShortcuts = true
        #expect(s.consonantShortcuts && !s.allowZFWJ)
        s.allowZFWJ = true
        #expect(s.allowZFWJ && !s.consonantShortcuts)
        #expect(s.advanced == .allowZFWJ)
        s.consonantShortcuts = true
        #expect(s.consonantShortcuts && !s.allowZFWJ)
    }

    @Test("turning off the option that is not on changes nothing (D22)")
    func turningOffTheOtherOptionKeepsState() {
        var s = DauSettings(advanced: .consonantShortcuts)
        s.allowZFWJ = false
        #expect(s.advanced == .consonantShortcuts)
        s.consonantShortcuts = false
        #expect(s.advanced == .off)
    }

    @Test("rules are unique per bundle ID and keep their order")
    func upsertReplacesInPlace() {
        var s = DauSettings.defaults
        s.upsert(AppRule(bundleID: "a"))
        s.upsert(AppRule(bundleID: "b"))
        s.upsert(AppRule(bundleID: "a", underline: true))
        #expect(s.appRules.map(\.bundleID) == ["a", "b"])
        #expect(s.rule(for: "a")?.underline == true)
        s.removeRule(for: "a")
        #expect(s.appRules.map(\.bundleID) == ["b"])
        let duplicated = DauSettings(appRules: [
            AppRule(bundleID: "x"), AppRule(bundleID: "x", underline: true),
        ])
        #expect(duplicated.appRules == [AppRule(bundleID: "x", underline: true)])
    }
}
