import AppKit

/// Tells a terminal from other apps by what the app declares, never by its name (D5): the role
/// Shell for a type of document, one it runs instead of opening (`CFBundleTypeRole`).
public enum TerminalApp {
    /// Whether the installed app with this bundle ID is a terminal; false when its Info.plist cannot
    /// be read (D18). Asks LaunchServices, so call it at an activation, not per key.
    public static func isTerminal(bundleID: String) -> Bool {
        let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID)
        return isTerminal(info: url.flatMap(Bundle.init(url:))?.infoDictionary)
    }

    static func isTerminal(info: [String: Any]?) -> Bool {
        let types = info?["CFBundleDocumentTypes"] as? [[String: Any]] ?? []
        return types.contains { $0["CFBundleTypeRole"] as? String == "Shell" }
    }
}
