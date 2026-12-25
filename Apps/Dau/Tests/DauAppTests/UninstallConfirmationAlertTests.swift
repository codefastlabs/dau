import Foundation
import Testing

@testable import Dau

@MainActor
@Suite("Uninstall confirmation alert (D16)")
struct UninstallConfirmationAlertTests {
    @Test("Among the input sources, the alert names the step the user takes first")
    func listed() {
        let ui = SystemUINames.system()
        let (alert, checkbox) = UninstallAlert.confirmation(isListed: true)
        #expect(alert.informativeText.contains(ui.systemSettings))
        #expect(
            alert.buttons.map(\.title) == [
                String(localized: "Uninstall"), String(localized: "Cancel"),
            ])
        #expect(checkbox.state == .off)
    }

    @Test("Not among them, the alert says confirming uninstalls at once and names no such step")
    func notListed() {
        let ui = SystemUINames.system()
        let (alert, checkbox) = UninstallAlert.confirmation(isListed: false)
        #expect(!alert.informativeText.contains(ui.systemSettings))
        #expect(alert.informativeText.contains(ui.trash))
        #expect(
            alert.buttons.map(\.title) == [
                String(localized: "Uninstall Now"), String(localized: "Cancel"),
            ])
        #expect(checkbox.state == .off)
    }

    @Test("Return confirms neither alert", arguments: [true, false])
    func noDefaultButton(_ isListed: Bool) {
        #expect(UninstallAlert.confirmation(isListed: isListed).0.buttons[0].keyEquivalent.isEmpty)
    }
}
