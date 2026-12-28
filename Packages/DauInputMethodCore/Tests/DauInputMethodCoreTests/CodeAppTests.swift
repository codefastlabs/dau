import Testing

@testable import DauInputMethodCore

@Suite("CodeApp: an app for writing code says it is one (D46)")
struct CodeAppTests {
    private static func info(_ types: [String: Any]...) -> [String: Any] {
        ["CFBundleDocumentTypes": types]
    }

    @Test("a terminal, and an editor of source code by its content type or its extension")
    func codeApps() {
        for type: [String: Any] in [
            ["CFBundleTypeRole": "Shell"],
            ["CFBundleTypeRole": "Editor", "LSItemContentTypes": ["public.c-source"]],
            ["CFBundleTypeRole": "Editor", "CFBundleTypeExtensions": ["txt", "js"]],
        ] {
            #expect(CodeApp.isCodeApp(info: Self.info(["CFBundleTypeRole": "Viewer"], type)))
        }
    }

    @Test("a browser that shows source code and an editor of plain text are not")
    func otherApps() {
        for type: [String: Any] in [
            ["CFBundleTypeRole": "Viewer", "CFBundleTypeExtensions": ["js"]],
            ["CFBundleTypeRole": "Editor", "LSItemContentTypes": ["public.plain-text"]],
            ["CFBundleTypeRole": "Editor", "CFBundleTypeExtensions": ["txt", "docx"]],
            ["LSItemContentTypes": ["public.c-source"]],
        ] {
            #expect(!CodeApp.isCodeApp(info: Self.info(type)))
        }
    }

    @Test("an Info.plist that is missing or odd is no such app (D18)")
    func oddInfo() {
        for info: [String: Any]? in [
            nil, [:], ["CFBundleDocumentTypes": "Editor"],
            Self.info(["CFBundleTypeRole": "Editor", "LSItemContentTypes": "public.c-source"]),
            Self.info(["CFBundleTypeRole": "Editor", "CFBundleTypeExtensions": [1, ""]]),
        ] {
            #expect(!CodeApp.isCodeApp(info: info))
        }
    }

    @Test("the installed Terminal is one; TextEdit, Notes and an unknown app are not")
    func installedApps() {
        #expect(CodeApp.isCodeApp(bundleID: "com.apple.Terminal"))
        for bundleID in ["com.apple.TextEdit", "com.apple.Notes", "com.example.not-installed"] {
            #expect(!CodeApp.isCodeApp(bundleID: bundleID))
        }
    }
}
