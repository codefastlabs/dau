import AppKit
import Testing

@testable import Dau

@MainActor
@Suite("About panel")
struct AboutPanelTests {
    @Test("the parentheses hold the build number on the official build, the commit otherwise (D25)")
    func build() {
        func inside(official: Bool, commit: String?, debug: Bool = false) -> String? {
            AppVersion.buildInParentheses(
                build: "6520", commit: commit, debug: debug, official: official)
        }
        #expect(inside(official: true, commit: "a1b2c3d") == "6520")
        #expect(inside(official: false, commit: "a1b2c3d") == "a1b2c3d")
        #expect(inside(official: false, commit: "a1b2c3d", debug: true) == "a1b2c3d, Debug")
        #expect(inside(official: false, commit: nil) == nil)
    }

    @Test("no build gives an empty version, so the panel never falls back to CFBundleVersion")
    func noBuild() {
        #expect(AboutPanel.options(build: nil)[.version] as? String == "")
        #expect(AboutPanel.options(build: "a1b2c3d")[.version] as? String == "a1b2c3d")
    }

    @Test("the credits link to the website and the repository")
    func links() {
        let credits = AboutPanel.credits()
        var urls: [URL] = []
        credits.enumerateAttribute(.link, in: NSRange(location: 0, length: credits.length)) {
            value, _, _ in
            if let url = value as? URL { urls.append(url) }
        }
        #expect(urls == [AboutPanel.websiteURL, AboutPanel.sourceURL])
    }
}
