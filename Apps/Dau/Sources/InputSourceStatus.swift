import AppKit
import Carbon
import DauShared
import Observation

/// Whether Dấu is among the user's enabled input sources, for the "Dấu isn’t turned on in
/// your input sources" banner; rechecked on activation and on input source changes.
@MainActor
@Observable
final class InputSourceStatus {
    /// nil when it cannot be told, which hides the banner (N5).
    private(set) var isEnabled: Bool?

    @ObservationIgnored private var tokens: [NSObjectProtocol] = []

    init() {
        refresh()
        let refresh: @Sendable (Notification) -> Void = { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
        tokens.append(
            NotificationCenter.default.addObserver(
                forName: NSApplication.didBecomeActiveNotification, object: nil, queue: .main,
                using: refresh))
        tokens.append(
            DistributedNotificationCenter.default().addObserver(
                forName: NSNotification.Name(
                    kTISNotifyEnabledKeyboardInputSourcesChanged as String),
                object: nil, queue: .main, using: refresh))
    }

    /// For previews and tests.
    init(fixed: Bool?) {
        isEnabled = fixed
    }

    func refresh() {
        isEnabled = Self.query()
    }

    /// Whether Dấu's Vietnamese mode is among the sources macOS stored as enabled, the same
    /// test as `SystemInputMethodInstaller.status()`; nil without an input method bundle.
    nonisolated static func query() -> Bool? {
        guard let modeID = inputModeID, let bundleID = inputMethodBundleID else {
            if logOnce.firstTime("status-no-embedded-mode") {
                installLogger.fault("event=status-no-embedded-mode")
            }
            return nil
        }
        return SystemTextInputSources.readStoredEnabledIDs(bundleID: bundleID).contains(modeID)
    }

    /// The Vietnamese input mode ID of the input method inside this app.
    nonisolated static let inputModeID: String? = InputMethodBundleFiles.info(
        at: Bundle.main.bundleURL.appendingPathComponent(
            "Contents/Library/Input Methods/DauInputMethod.app"))?
        .vietnameseModeID

    /// Bundle ID of the input method shipped inside this app.
    nonisolated static let inputMethodBundleID: String? = {
        let url = Bundle.main.bundleURL
            .appendingPathComponent("Contents/Library/Input Methods/DauInputMethod.app")
        return Bundle(url: url)?.bundleIdentifier
    }()
}
