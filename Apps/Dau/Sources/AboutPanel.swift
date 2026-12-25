import AppKit

/// "About Dấu": the system's About panel (D9) with the build D25 names, a line on what Dấu is
/// and its links. The copyright line is `NSHumanReadableCopyright` (InfoPlist.xcstrings).
@MainActor
enum AboutPanel {
    /// The website in the language the app shows (D41).
    static var websiteURL: URL {
        websiteURL(language: Bundle.main.preferredLocalizations.first)
    }
    static let sourceURL = URL(string: "https://github.com/codefastlabs/dau")!

    /// The site does not switch by itself: Vietnamese is at the root, English at /en (D45).
    static func websiteURL(language: String?) -> URL {
        URL(string: "https://dau.codefastlabs.com" + (language == "vi" ? "" : "/en"))!
    }

    static func show() {
        NSApp.orderFrontStandardAboutPanel(
            options: options(build: AppVersion.buildInParentheses))
    }

    /// An empty `build` leaves the parentheses out; without the key the panel would show
    /// `CFBundleVersion`, which is no commit.
    static func options(build: String?) -> [NSApplication.AboutPanelOptionKey: Any] {
        [.version: build ?? "", .credits: credits()]
    }

    /// The panel's info area: the tagline, then both links on one line.
    static func credits() -> NSAttributedString {
        let text = NSMutableAttributedString(
            string: String(localized: "Vietnamese input method for macOS") + "\n")
        text.append(link(String(localized: "Website"), to: websiteURL))
        let emSpace = "\u{2003}"
        text.append(NSAttributedString(string: emSpace))
        text.append(link(String(localized: "Source Code on GitHub"), to: sourceURL))
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        paragraph.paragraphSpacing = 4
        text.addAttributes(
            [
                .font: NSFont.systemFont(ofSize: NSFont.smallSystemFontSize),
                .foregroundColor: NSColor.labelColor,
                .paragraphStyle: paragraph,
            ], range: NSRange(location: 0, length: text.length))
        return text
    }

    private static func link(_ title: String, to url: URL) -> NSAttributedString {
        NSAttributedString(string: title, attributes: [.link: url])
    }
}
