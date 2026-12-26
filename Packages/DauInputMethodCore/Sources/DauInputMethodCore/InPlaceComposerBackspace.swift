import DauEngine
import Foundation

/// What a ⌫ inside the word deleted in the app (D11 "⌫ chưa được xác nhận").
extension InPlaceComposer {
    /// The keys a word keeps after a ⌫ (D32) may make a later key replace letters: at the word's
    /// end (D4), at the eighth letter (D33), or where a tone returns to its letter. The place is
    /// wrong when the ⌫ deleted something the app had put after the word, a line break of its own
    /// or a suggestion. So the first key they matter to asks what the ⌫ deleted; when the app does
    /// not show it, the word goes on from the text shown.
    mutating func settleBackspace(
        before key: UnseenWordEnd.Key, engine: inout VietEngine, client: some InPlaceClient
    ) {
        // The key goes on the restored word, which replaces the one on screen (D20).
        let goesOnRestoredWord = thisKey.previous.firstRetypedKey?.typed == 0
        guard goesOnRestoredWord || wordState.backspaceUnconfirmed,
            // Return and Tab replace nothing there (D4 "Ô chọn rồi gõ").
            key != .wordEnd || activation.field.classification != .selectsThenTypes
        else { return }
        var byKeys = engine
        var fromText = engine
        fromText.goOnFromTextShown()
        let (action, actionFromText) = (byKeys.apply(key), fromText.apply(key))
        let probes =
            activation.field.isProbing && !activation.probedEarly
            && wordChangesAtEnd(byKeys) && !wordChangesAtEnd(fromText)
        guard goesOnRestoredWord || probes || action.replacesText || action != actionFromText
        else { return }
        wordState.backspaceUnconfirmed = false
        if isBackspaceConfirmed(engine, key, client: client) {
            thisKey.replacesByKeysAfterBackspace = actionFromText == .passThrough
        } else {
            engine.goOnFromTextShown()
            thisKey.previous.firstRetypedKey = nil
        }
    }

    /// The app's caret is the followed one, or the text read shows the letters left of the word
    /// right before the caret or before a word end the input method never saw.
    private mutating func isBackspaceConfirmed(
        _ word: VietEngine, _ key: UnseenWordEnd.Key, client: some InPlaceClient
    ) -> Bool {
        // A Return the app kept and the ⌫ that deleted it leave the caret where it was.
        let selection = askSelection(client: client) { composer, answer in
            !composer.readUnavailable
                && composer.unseenEnd(at: answer, (word, key), client: client) != nil
        }
        if selection.location == tracker.followed.caret { return true }
        guard word.isComposing, !readUnavailable,
            ClientRange.isUsable(position: selection.location),
            let read = readOnce(before: selection.location, client: client)
        else { return false }
        return Self.endsWithWord(Array(read.utf16), word.shown)
            || unseenEnd(at: selection, (word, key), client: client) != nil
    }
}

extension VietEngine {
    fileprivate mutating func apply(_ key: UnseenWordEnd.Key) -> Action {
        switch key {
        case .character(let scalar): handle(scalar)
        case .wordEnd: endWord()
        case .other: .passThrough
        }
    }
}

extension Action {
    /// More than text put in at the caret.
    fileprivate var replacesText: Bool {
        if case .replace(let deleteCount, _) = self { return deleteCount > 0 }
        return false
    }
}
