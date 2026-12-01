/// Whether a controller has run its activation work, and which app its client belongs to.
///
/// IMK calls `activateServer` before the first key of a session, except right after the
/// input method is reinstalled: an app whose text field already had focus sends keys to
/// the new controller and never activates it (IMKCapabilities.md section 4.5). So the
/// first key of a controller that was never activated runs the activation work itself,
/// with that key's client. Every `activateServer` stays an activation, whether or not a
/// key activated the controller before it.
public struct ClientActivation {
    /// Where `app` came from at the last activation.
    public enum AppSource: Equatable, Sendable {
        /// The client's `bundleIdentifier()`.
        case client
        /// The frontmost app, because the client gave no bundle ID (seen in Chrome).
        case frontmost
        /// Neither is known; `app` is "?" (D18).
        case unknown
    }

    /// Bundle ID of the client app, for perf logs and the per-app rule (D5, D13); "?"
    /// until an activation reads it. Read once per activation, never per key (N3).
    public private(set) var app = "?"
    public private(set) var appSource = AppSource.unknown
    public private(set) var hasActivated = false

    public init() {}

    /// The key being handled arrives before any activation: the caller runs the
    /// activation work with this key's client, then handles the key.
    public var keyNeedsActivation: Bool { !hasActivated }

    /// Records an activation and reads the client app. `clientBundleID` is asked once;
    /// `frontmost` only when the client gives no bundle ID, because the frontmost app is
    /// the one receiving keys. An empty ID counts as none.
    public mutating func activate(clientBundleID: () -> String?, frontmost: () -> String?) {
        hasActivated = true
        if let id = clientBundleID(), !id.isEmpty {
            app = id
            appSource = .client
        } else if let id = frontmost(), !id.isEmpty {
            app = id
            appSource = .frontmost
        } else {
            app = "?"
            appSource = .unknown
        }
    }
}
