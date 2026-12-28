import DauShared

/// Every "keys → result" shown in Settings, keys from the mockup and results from the
/// engine (`TypingPreview`), so the window shows only what Dấu really types (N5).
enum SettingsSamples {
    /// "Preview" on "Typing" with the user's settings; without "Free mark placement" the
    /// tone keys follow the vowel directly (D28).
    static func preview(_ settings: DauSettings) -> TypingExample {
        let keys: String
        switch (settings.typingMethod, settings.freeMarking) {
        case (.vni, true): keys = "hoa2 binh2, tie61ng Vie65t"
        case (.vni, false): keys = "hoa2 bi2nh, tie61ng Vie65t"
        case (_, true): keys = "hoaf binhf, tieengs Vieetj"
        case (_, false): keys = "hoaf bifnh, tieesng Vieejt"
        }
        return TypingExample(keys: keys, options: settings.engineOptions)
    }

    /// The "Smart Typing" examples use the user's typing method with automatic restore
    /// on, since they describe what that switch does.
    static func smart(
        _ keys: String, after displayed: String = "",
        _ method: DauSettings.TypingMethod
    ) -> TypingExample {
        let settings = DauSettings(typingMethod: method, autoRestore: true)
        return TypingExample(keys: keys, after: displayed, options: settings.engineOptions)
    }

    /// Foreign words come back as typed, Vietnamese words keep their marks (D4).
    static func restore(_ method: DauSettings.TypingMethod) -> [TypingExample] {
        let sentences =
            method == .vni
            ? ["Chu1c ba5n weekend vui ve3", "Ga85p nhau o73 Sunrise nhe1"]
            : ["Chucs banj weekend vui ver", "Gawpj nhau owr Sunrise nhes"]
        return sentences.map { smart($0, method) }
    }

    /// Both English-looking and a valid syllable: Vietnamese wins (D4, D36).
    static func vietnameseWins(_ method: DauSettings.TypingMethod) -> TypingExample {
        smart(method == .vni ? "lan2" : "car", method)
    }

    /// Doubling the mark key keeps the original letters (D4, D26).
    static func keepOriginal(_ method: DauSettings.TypingMethod) -> TypingExample {
        smart(method == .vni ? "lan22" : "carr", method)
    }

    /// The hint under the onboarding's try-it field (step 3), for the chosen method.
    static func tryIt(_ method: DauSettings.TypingMethod) -> TypingExample {
        let keys = method == .vni ? "to6i ye6u tie61ng Vie65t" : "tooi yeeu tieengs Vieetj"
        return TypingExample(keys: keys, options: DauSettings(typingMethod: method).engineOptions)
    }

    /// The tone-fix hint under the onboarding's try-it field (step 3).
    static func toneFix(_ method: DauSettings.TypingMethod) -> ToneFix {
        let settings = DauSettings(typingMethod: method)
        return method == .vni
            ? ToneFix(typed: "toan1", removeKey: "0", changeKey: "2", settings: settings)
            : ToneFix(typed: "toans", removeKey: "z", changeKey: "f", settings: settings)
    }

    /// "Add marks to typed words" (D20): "hoc" is already in the app, then the nặng key.
    static func addMarks(_ method: DauSettings.TypingMethod) -> TypingExample {
        smart(method == .vni ? "5" : "j", after: "hoc", method)
    }

    /// "Capitalize the start of sentences" (D46), typed without ⇧ with that switch on.
    static func capitalizeSentences(_ method: DauSettings.TypingMethod) -> TypingExample {
        TypingExample(
            keys: method == .vni
                ? "ca3m o7n ba5n. he5n ga85p la5i." : "camr own banj. henj gawpj laij.",
            options: DauSettings(typingMethod: method).engineOptions, capitalizesSentences: true)
    }
}

/// A word typed with the wrong tone, and the keys that remove or change that tone.
struct ToneFix {
    let typed: String
    let removeKey: String
    let changeKey: String
    let removed: TypingExample
    let changed: TypingExample

    init(typed: String, removeKey: String, changeKey: String, settings: DauSettings) {
        self.typed = typed
        self.removeKey = removeKey
        self.changeKey = changeKey
        removed = TypingExample(keys: typed + removeKey, options: settings.engineOptions)
        changed = TypingExample(keys: typed + changeKey, options: settings.engineOptions)
    }
}
