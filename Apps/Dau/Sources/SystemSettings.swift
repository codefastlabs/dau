import AppKit

/// Opens panes of System Settings; Dấu never changes system settings itself (N4).
enum SystemSettings {
    static func openKeyboard() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.Keyboard-Settings.extension") {
            NSWorkspace.shared.open(url)
        }
    }

    /// Keyboard settings with the Input Sources "Edit…" sheet open (the `?InputSources` query,
    /// macOS 27.2), where the user removes Dấu in the uninstall.
    static func openInputSources() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.Keyboard-Settings.extension?InputSources") {
            NSWorkspace.shared.open(url)
        }
    }
}
