import AppKit
import UniformTypeIdentifiers

/// Tells an app for writing code, where a line starts no sentence (D46), by what the app declares,
/// never by its name (D5): it is a terminal, or it edits a type of document that is source code.
public enum CodeApp {
    /// Whether the installed app with this bundle ID is one; false when its Info.plist cannot be
    /// read (D18). Call it once per activation, as `TerminalApp.isTerminal`.
    public static func isCodeApp(bundleID: String) -> Bool {
        let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID)
        return isCodeApp(info: url.flatMap(Bundle.init(url:))?.infoDictionary)
    }

    static func isCodeApp(info: [String: Any]?) -> Bool {
        if TerminalApp.isTerminal(info: info) { return true }
        let types = info?["CFBundleDocumentTypes"] as? [[String: Any]] ?? []
        return types.contains { type in
            guard type["CFBundleTypeRole"] as? String == "Editor" else { return false }
            let identifiers = type["LSItemContentTypes"] as? [String] ?? []
            let extensions = type["CFBundleTypeExtensions"] as? [String] ?? []
            return identifiers.contains { isSourceCode(UTType($0)) }
                || extensions.contains { isSourceCode(UTType(filenameExtension: $0)) }
        }
    }

    private static func isSourceCode(_ type: UTType?) -> Bool {
        type?.conforms(to: .sourceCode) ?? false
    }
}
