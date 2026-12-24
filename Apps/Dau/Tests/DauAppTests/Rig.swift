import Foundation
import Testing

@testable import Dau

@MainActor
struct Rig {
    let files = FakeFiles()
    let owner = FakeOwner()
    let tis = FakeTextInputSources()
    let processes = FakeProcesses()
    let settings = FakeSettings()
    let caches = FakeCaches()
    let installer: SystemInputMethodInstaller

    init(
        installed: InputMethodBundleInfo? = nil, sources: [FakeTextInputSources.Source] = []
    ) {
        files.installed = installed
        tis.all = sources + [FakeTextInputSources.us]
        let counter = Counter()
        let keyboardOpened = Counter()
        self.counter = counter
        self.keyboardOpened = keyboardOpened
        installer = SystemInputMethodInstaller(
            files: files, owner: owner, sources: tis, processes: processes,
            settings: settings, caches: caches,
            deleteSharedData: {
                counter.value += 1
                return true
            },
            openInputSources: { keyboardOpened.value += 1 })
    }

    let counter: Counter
    /// How many times Keyboard settings were opened.
    let keyboardOpened: Counter
    @MainActor final class Counter { var value = 0 }
}
