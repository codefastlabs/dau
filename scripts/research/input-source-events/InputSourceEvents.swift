// Tool of scripts/research/input-source-events/run.sh. Two processes run side by side, so the
// reads of one cannot refresh what the other is waiting to be told:
//   reader SECONDS   reads the stored list every 5 ms and prints when Dấu's entry changes
//   listener SECONDS prints what macOS tells a process that waits (the events: run.sh)
// A line is "<ms since boot> TAB <event> TAB <detail>".
import AppKit
import Carbon

let bundleID = "com.codefastlabs.dau.inputmethod.Dau"
let domain = "com.apple.inputsources"
let storedKey = "AppleEnabledThirdPartyInputSources"

func now() -> Double { Double(DispatchTime.now().uptimeNanoseconds) / 1_000_000 }

func emit(_ event: String, _ detail: String, at time: Double = now()) {
    print(String(format: "%.1f", time), event, detail, separator: "\t")
    fflush(stdout)
}

/// As `SystemTextInputSources.readStoredEnabledIDs` reads it.
func storedState() -> String {
    CFPreferencesAppSynchronize(domain as CFString)
    let entries =
        CFPreferencesCopyAppValue(storedKey as CFString, domain as CFString) as? [[String: Any]]
    let listed = (entries ?? []).contains { $0["Bundle ID"] as? String == bundleID }
    return listed ? "on" : "off"
}

func selectedSource() -> String {
    guard let source = TISCopyCurrentKeyboardInputSource()?.takeRetainedValue(),
        let raw = TISGetInputSourceProperty(source, kTISPropertyInputSourceID)
    else { return "?" }
    return Unmanaged<CFString>.fromOpaque(raw).takeUnretainedValue() as String
}

func read(seconds: Double) {
    let end = now() + seconds * 1000
    var last = storedState()
    emit("stored-start", last)
    while now() < end {
        usleep(5000)
        let state = storedState()
        if state != last { emit("stored-changed", state) }
        last = state
    }
}

@MainActor
final class Listener: NSObject {
    private let defaults = UserDefaults(suiteName: domain)
    private var lastSource = selectedSource()

    func start() {
        defaults?.addObserver(self, forKeyPath: storedKey, options: [], context: nil)
        let center = DistributedNotificationCenter.default()
        center.addObserver(
            self, selector: #selector(enabledChanged),
            name: Notification.Name(kTISNotifyEnabledKeyboardInputSourcesChanged as String),
            object: nil, suspensionBehavior: .deliverImmediately)
        center.addObserver(
            self, selector: #selector(selectedChanged),
            name: Notification.Name(kTISNotifySelectedKeyboardInputSourceChanged as String),
            object: nil, suspensionBehavior: .deliverImmediately)
        emit("listener-start", lastSource)
    }

    nonisolated override func observeValue(
        forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey: Any]?,
        context: UnsafeMutableRawPointer?
    ) {
        let time = now()
        emit("stored-observed", storedState(), at: time)
    }

    @objc private func enabledChanged() {
        let time = now()
        emit("enabled-notified", storedState(), at: time)
    }

    @objc private func selectedChanged() {
        let time = now()
        let source = selectedSource()
        emit("selected-notified", source, at: time)
        if source == lastSource { followSource(from: time) }
        lastSource = source
    }

    /// The notification came first: reads again, letting the run loop turn, until the source
    /// moves or a second passes.
    private func followSource(from time: Double) {
        let source = selectedSource()
        if source != lastSource {
            lastSource = source
            emit("selected-caught-up", "\(source) after \(Int(now() - time)) ms")
        } else if now() - time < 1000 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.002) {
                self.followSource(from: time)
            }
        } else {
            emit("selected-same", source)
        }
    }
}

let arguments = CommandLine.arguments
guard arguments.count == 3, let seconds = Double(arguments[2]) else { exit(2) }
switch arguments[1] {
case "reader":
    read(seconds: seconds)
case "listener":
    MainActor.assumeIsolated {
        let app = NSApplication.shared
        app.setActivationPolicy(.prohibited)
        let listener = Listener()
        listener.start()
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds) { exit(0) }
        withExtendedLifetime(listener) { app.run() }
    }
default:
    exit(2)
}
