import Foundation
import Testing

@testable import DauInputMethodCore

@Suite("HostApp (input menu › Dấu Settings…)")
struct HostAppTests {
    @Test("the app an input method bundle is nested in")
    func enclosingApp() {
        let nested = URL(
            fileURLWithPath:
                "/Applications/Dau.app/Contents/Library/Input Methods/DauInputMethod.app")
        #expect(HostApp.enclosingApp(of: nested)?.path == "/Applications/Dau.app")
    }

    @Test("an installed copy is not nested in any app")
    func installedCopy() {
        let installed = URL(
            fileURLWithPath: "/Users/someone/Library/Input Methods/DauInputMethod.app")
        #expect(HostApp.enclosingApp(of: installed) == nil)
        #expect(HostApp.enclosingApp(of: URL(fileURLWithPath: "/DauInputMethod.app")) == nil)
    }
}
