import Testing

@testable import DauInputMethodCore

@Suite("TerminalApp: a terminal says it is one (D13)")
struct TerminalAppTests {
    @Test("the role Shell for one type of document is enough; other roles are not")
    func roles() {
        func types(_ roles: String...) -> [String: Any] {
            ["CFBundleDocumentTypes": roles.map { ["CFBundleTypeRole": $0] }]
        }
        #expect(TerminalApp.isTerminal(info: types("Editor", "Shell")))
        #expect(!TerminalApp.isTerminal(info: types("Editor", "Viewer", "None")))
    }

    @Test("an Info.plist that is missing or odd is no terminal (D18)")
    func oddInfo() {
        for info: [String: Any]? in [
            nil, [:], ["CFBundleDocumentTypes": "Shell"], ["CFBundleDocumentTypes": ["Shell"]],
            ["CFBundleDocumentTypes": [["CFBundleTypeRole": 1]]],
        ] {
            #expect(!TerminalApp.isTerminal(info: info))
        }
    }

    @Test("the installed Terminal is one; TextEdit and an unknown app are not")
    func installedApps() {
        #expect(TerminalApp.isTerminal(bundleID: "com.apple.Terminal"))
        #expect(!TerminalApp.isTerminal(bundleID: "com.apple.TextEdit"))
        #expect(!TerminalApp.isTerminal(bundleID: "com.example.not-installed"))
    }
}
