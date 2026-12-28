import DauEngine
import DauShared
import Foundation
import Testing

@testable import DauInputMethodCore

/// In-place mode end to end: keys → composer → fake document.
struct InPlaceSession {
    var engine: VietEngine
    var composer = InPlaceComposer()
    let doc: FakeDocument
    var kinds: [PerfLog.Kind] = []
    var consumed: [Bool] = []
    /// What waiting for the ⌫ before each key did (N3 "Ngoại lệ sau ⌫ chưa áp"), nil: no wait.
    var waits: [InPlaceComposer.BackspaceWait?] = []
    /// What each key deletes when it is a ⌫ in a word (D11 "⌫ trong từ").
    var backspaceTargets: [InPlaceComposer.BackspaceTarget?] = []
    /// `selectedRange` calls of each key, the probe after a replacement (`FieldReplacement`) left out.
    var selectionCounts: [Int] = []
    #if DEBUG
        var traces: [InPlaceComposer.TypedWordRead?] = []
        var diffs: [Bool?] = []
    #endif
    /// Keys that made more than one `insertText` or `selectedRange`, or more than one read
    /// (must stay 0, N3).
    var overCalls = 0
    /// Seconds between keys.
    var interval: TimeInterval = 0.2

    init(_ text: String = "", settings: DauSettings = .defaults) {
        engine = VietEngine(options: settings.engineOptions)
        composer.addMarksEnabled = settings.addMarksToTypedWords
        composer.capitalizesSentences = settings.capitalizeSentences
        doc = FakeDocument(text)
    }

    mutating func key(_ route: KeyRoute) {
        doc.now += interval
        let before = doc.calls.count
        let outcome = composer.handle(route, time: doc.now, engine: &engine, client: doc)
        let made = doc.calls[before...]
        let inserts = made.filter { if case .insert = $0 { true } else { false } }.count
        let selections = made.filter { $0 == .selectedRange }.count
        let reads = made.filter { if case .read = $0 { true } else { false } }.count
        if inserts > 1 || selections > 1 + outcome.allowedExtraAsks || reads > 1 { overCalls += 1 }
        kinds.append(outcome.kind)
        consumed.append(outcome.consumed)
        waits.append(outcome.backspaceWait)
        backspaceTargets.append(outcome.backspaceTarget)
        selectionCounts.append(selections - (outcome.fieldProbe == nil ? 0 : 1))
        #if DEBUG
            traces.append(outcome.typedWordRead)
            diffs.append(outcome.seedDiffers)
        #endif
        if leftToApp(route, outcome) {
            doc.defaultAction(route)
        }
    }

    /// ⌘ goes up with no key reaching the input method (`UnseenShortcut`): the app ran a menu
    /// key equivalent, or ⌘ was pressed alone. At most one `selectedRange`, no other call.
    mutating func commandUp() {
        doc.now += interval
        let before = doc.calls.count
        let outcome = composer.unseenShortcut(time: doc.now, engine: &engine, client: doc)
        if doc.calls[before...].contains(where: { $0 != .selectedRange })
            || doc.calls.count - before > 1
        {
            overCalls += 1
        }
        kinds.append(outcome.kind)
        consumed.append(outcome.consumed)
    }

    /// `⌫` Backspace, `␡` one the app spends on something of its own, `←` an arrow (reset), `⏎`
    /// Return; anything else is a character.
    mutating func type(_ keys: String) {
        for c in keys.unicodeScalars {
            switch c {
            case "⌫": key(.backspace)
            case "␡":
                doc.spentBackspaces += 1
                key(.backspace)
            case "←": key(.ignore)
            case "⏎": key(.endWord)
            default: key(.character(c))
            }
        }
    }

    /// Text already in the app before the session (the engine knows nothing about it).
    var reads: Int { doc.calls.filter { if case .read = $0 { true } else { false } }.count }
}
