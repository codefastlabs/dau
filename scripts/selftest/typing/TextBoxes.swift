// Finds, focuses and reads the text boxes of a running app through the Accessibility API, and runs
// its menu commands. Compiled and called by boxes.sh. It sends no letter: the keys of a test go
// through KeySender.swift.
//
// Usage: text-boxes locked                          prints 1 when the screen is locked, else 0
//        text-boxes front                           the bundle ID of the app in front
//        text-boxes running BUNDLE                  exit 0 when the app runs, else 4
//        text-boxes list BUNDLE [--short] [--web]   the text boxes of every window, one kind a line:
//                                                   editable, kind, label, place, size, web class,
//                                                   count (separated by TABs)
//        text-boxes menus BUNDLE [REGEX]            menu commands with their shortcuts
//        text-boxes menu BUNDLE "File>New Note"     runs that menu command
//        text-boxes button BUNDLE NAME              presses the button NAME of a window or its sheet
//        text-boxes focus BUNDLE KIND LABEL [N]     focuses the N-th box (default 1) of role KIND
//                                                   whose label, identifier or web class holds LABEL,
//                                                   or with "=LABEL" is exactly it; clicks it when
//                                                   the app does not move the focus on request, and
//                                                   exits 6 when the focus is still elsewhere
//        text-boxes set BUNDLE TEXT                 puts TEXT in the box that has the focus, typing
//                                                   nothing
//        text-boxes row BUNDLE TEXT                 selects the first row of a list whose box holds
//                                                   exactly TEXT, and no other row
//        text-boxes focused BUNDLE                  the box that has the focus: kind, label,
//                                                   identifier, editable, characters in it (spaces
//                                                   at the ends do not count: a page keeps some in
//                                                   an empty editor)
//        text-boxes text BUNDLE                     the text of that box, without a completion the
//                                                   app selected after the caret
//        text-boxes completion BUNDLE               that completion
//        text-boxes title BUNDLE                    the title of its front window
//        text-boxes window BUNDLE                   the number screencapture -l knows that window by
//        text-boxes holds BUNDLE TEXT               exit 0 when an element of its windows shows TEXT
//        text-boxes esc BUNDLE                      sends Esc to that app alone
//        text-boxes close BUNDLE                    closes its front window
//        text-boxes quit BUNDLE                     asks every copy of it to quit, as the Dock does
//   --web turns on the interface tree of a Chromium page, which is built only when asked.
//   --short cuts labels, for apps whose labels name people.
// Only `text` and `completion` print what a box holds; the caller reads it after typing.
//
// Exit: 2 bad call, 3 no Accessibility permission, 4 the app is not running, 5 no box or no text,
// 6 no such command, button or box.
import AppKit
import ApplicationServices

func fail(_ message: String, _ code: Int32) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(code)
}

typealias Element = AXUIElement

func value(_ element: Element, _ name: String) -> CFTypeRef? {
    var result: CFTypeRef?
    return AXUIElementCopyAttributeValue(element, name as CFString, &result) == .success
        ? result : nil
}
func string(_ element: Element, _ name: String) -> String {
    (value(element, name) as? String) ?? ""
}
func elements(_ element: Element, _ name: String) -> [Element] {
    (value(element, name) as? [Element]) ?? []
}
func isSettable(_ element: Element, _ name: String) -> Bool {
    var settable = DarwinBoolean(false)
    return AXUIElementIsAttributeSettable(element, name as CFString, &settable) == .success
        && settable.boolValue
}

/// A box a person can type into, as the interface tree describes it.
struct TextBox {
    let element: Element
    let kind: String
    /// The kinds of the containers around it that tell where it is, outermost first.
    let place: String

    var labels: [String] {
        ["AXPlaceholderValue", "AXTitle", "AXDescription", "AXHelp", "AXRoleDescription"]
            .map { string(element, $0) }.filter { !$0.isEmpty }
    }
    var identifier: String { string(element, "AXIdentifier") }
    var webClass: String {
        ((value(element, "AXDOMClassList") as? [String]) ?? []).joined(separator: ".")
    }
    var isEditable: Bool { isSettable(element, "AXValue") }

    func matches(kind wanted: String, label: String) -> Bool {
        guard kind.split(separator: "/").contains(Substring(wanted)) else { return false }
        let names = labels + [identifier, webClass]
        if label.hasPrefix("=") { return names.contains(String(label.dropFirst())) }
        return label.isEmpty || names.contains { $0.localizedCaseInsensitiveContains(label) }
    }
}

let boxRoles: Set<String> = ["AXTextField", "AXTextArea", "AXComboBox"]
let placeRoles: Set<String> = [
    "AXSheet", "AXPopover", "AXToolbar", "AXWebArea", "AXTabGroup", "AXTable", "AXOutline",
    "AXList",
    "AXLayoutArea", "AXBrowser",
]
/// Lists hold one row per file, message or note: three rows show the kinds of box they have.
let longListRoles: Set<String> = ["AXTable", "AXOutline", "AXList", "AXBrowser", "AXGrid"]

func kind(of element: Element) -> String {
    let subrole = string(element, "AXSubrole")
    return string(element, "AXRole") + (subrole.isEmpty ? "" : "/" + subrole)
}

/// The text boxes of the app's windows, in the order of the tree; of a long list, those of its first
/// rows unless every row is asked for.
func textBoxes(in app: Element, everyRow: Bool = false) -> [TextBox] {
    let deadline = Date().addingTimeInterval(9)
    let limit = 7000
    var found: [TextBox] = []
    var queue: [(Element, String, Int)] = elements(app, "AXWindows").map { ($0, "", 0) }
    var index = 0
    while index < queue.count, index < limit, Date() < deadline {
        let (element, place, depth) = queue[index]
        index += 1
        let role = string(element, "AXRole")
        let subrole = string(element, "AXSubrole")
        // A page's editor can be a plain group that takes text.
        let isPageEditor =
            place.contains("AXWebArea") && role == "AXGroup" && isSettable(element, "AXValue")
        if boxRoles.contains(role) || isPageEditor {
            found.append(
                TextBox(
                    element: element, kind: role + (subrole.isEmpty ? "" : "/" + subrole),
                    place: place))
        }
        guard depth < 60 else { continue }
        let children = elements(element, "AXChildren")
        let isCut = !everyRow && longListRoles.contains(role)
        let kept = isCut ? Array(children.prefix(3)) : children
        let here = placeRoles.contains(role) ? place + (place.isEmpty ? "" : "›") + role : place
        queue += kept.map { ($0, here, depth + 1) }
    }
    return found
}

/// The window a person sees as the app's front one. A browser lists its offer to translate the page
/// first, as a window of its own that no one can close with the usual button.
func frontWindow(of app: Element) -> Element? {
    let windows = elements(app, "AXWindows")
    return windows.first { value($0, "AXCloseButton") != nil } ?? windows.first
}

/// The box that has the keyboard focus. A panel such as Spotlight never makes its app the front
/// one, so the app is asked itself, not the system.
func focusedBox(of app: Element) -> TextBox? {
    guard let raw = value(app, "AXFocusedUIElement") else { return nil }
    let element = raw as! Element
    return TextBox(element: element, kind: kind(of: element), place: "")
}

func frame(of element: Element) -> CGRect? {
    var origin = CGPoint.zero
    var size = CGSize.zero
    guard let place = value(element, "AXPosition"), let extent = value(element, "AXSize"),
        AXValueGetValue(place as! AXValue, .cgPoint, &origin),
        AXValueGetValue(extent as! AXValue, .cgSize, &size)
    else { return nil }
    return CGRect(origin: origin, size: size)
}

/// Whether the keys go to that box, waiting up to a second: the reply to a request for the focus
/// comes before the focus moves, and some apps answer it without moving anything.
func hasFocus(_ element: Element, in app: Element) -> Bool {
    for _ in 0..<10 {
        if let focused = focusedBox(of: app)?.element,
            CFEqual(focused, element)
                || (string(focused, "AXRole") == string(element, "AXRole")
                    && frame(of: focused) == frame(of: element))
        {
            return true
        }
        usleep(100_000)
    }
    return false
}

/// Clicks the middle of a box and puts the pointer back.
func click(_ element: Element) {
    guard let box = frame(of: element) else { return }
    let middle = CGPoint(x: box.midX, y: box.midY)
    let before = CGEvent(source: nil)?.location
    for type in [CGEventType.mouseMoved, .leftMouseDown, .leftMouseUp] {
        CGEvent(
            mouseEventSource: nil, mouseType: type, mouseCursorPosition: middle, mouseButton: .left)?
            .post(tap: .cghidEventTap)
        usleep(40_000)
    }
    if let before {
        CGEvent(
            mouseEventSource: nil, mouseType: .mouseMoved, mouseCursorPosition: before,
            mouseButton: .left)?.post(tap: .cghidEventTap)
    }
}

/// The text of a box, and the completion the app added after the caret and selected.
func textAndCompletion(of box: TextBox) -> (text: String, completion: String)? {
    guard let whole = value(box.element, "AXValue") as? String else { return nil }
    var range = CFRange()
    guard let raw = value(box.element, "AXSelectedTextRange"),
        AXValueGetValue(raw as! AXValue, .cfRange, &range), range.length > 0
    else { return (whole, "") }
    let units = whole as NSString
    guard range.location >= 0, range.location + range.length == units.length else {
        return (whole, "")
    }
    return (units.substring(to: range.location), units.substring(from: range.location))
}

/// A name without the differences a person does not see: dots at the end, case, kind of apostrophe.
func plain(_ name: String) -> String {
    name.replacingOccurrences(of: "…", with: "").replacingOccurrences(of: "...", with: "")
        .replacingOccurrences(of: "’", with: "'")
        .trimmingCharacters(in: .whitespaces).lowercased()
}

/// Menus whose items are the user's own files, pages and people.
let privateMenus: Set<String> = [
    "Apple", "Services", "Dịch vụ", "Open Recent", "Recent Folders", "Recent Items",
    "Recently Closed", "Open With", "Always Open With", "Move to", "Move To", "Undo", "Redo",
]

/// Visits the menu commands in order until `visit` returns true.
@discardableResult
func visitMenus(_ element: Element, path: [String] = [], _ visit: (Element, [String]) -> Bool)
    -> Bool
{
    for child in elements(element, "AXChildren") {
        if string(child, "AXRole") == "AXMenu" {
            if visitMenus(child, path: path, visit) { return true }
            continue
        }
        let title = string(child, "AXTitle")
        guard !title.isEmpty, !privateMenus.contains(title) else { continue }
        if visit(child, path + [title]) || visitMenus(child, path: path + [title], visit) {
            return true
        }
    }
    return false
}

func shortcut(of item: Element) -> String {
    let key = string(item, "AXMenuItemCmdChar")
    guard !key.isEmpty else { return "" }
    let modifiers = (value(item, "AXMenuItemCmdModifiers") as? Int) ?? 0
    return (modifiers & 4 != 0 ? "⌃" : "") + (modifiers & 2 != 0 ? "⌥" : "")
        + (modifiers & 1 != 0 ? "⇧" : "") + (modifiers & 8 == 0 ? "⌘" : "") + key
}

func cut(_ text: String, to count: Int) -> String {
    let line = text.split(whereSeparator: \.isNewline).joined(separator: " ")
    return line.count > count ? line.prefix(count) + "…" : line
}

// MARK: Commands

let arguments = Array(CommandLine.arguments.dropFirst())
guard let command = arguments.first else { fail("text-boxes: thiếu lệnh", 2) }
if command == "locked" {
    let session = CGSessionCopyCurrentDictionary() as? [String: Any]
    print((session?["CGSSessionScreenIsLocked"] as? Int) ?? 0)
    exit(0)
}
if command == "front" {
    // NSWorkspace learns which app is in front from the run loop, which a tool never runs itself.
    RunLoop.current.run(mode: .default, before: Date())
    print(NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? "")
    exit(0)
}
let options = Set(arguments.filter { $0.hasPrefix("--") })
let operands = arguments.dropFirst().filter { !$0.hasPrefix("--") }
guard let bundle = operands.first else { fail("text-boxes: thiếu bundle ID", 2) }
let candidates = NSRunningApplication.runningApplications(withBundleIdentifier: bundle)
guard
    let running = candidates.first(where: { $0.activationPolicy != .prohibited })
        ?? candidates.first
else { fail("không chạy: \(bundle)", 4) }
if command == "running" { exit(0) }
guard AXIsProcessTrusted() else { fail("chưa có quyền Trợ năng", 3) }
let app = AXUIElementCreateApplication(running.processIdentifier)
AXUIElementSetMessagingTimeout(app, 1.5)
if options.contains("--web") {
    for name in ["AXManualAccessibility", "AXEnhancedUserInterface"] {
        AXUIElementSetAttributeValue(app, name as CFString, kCFBooleanTrue)
    }
}
func operand(_ index: Int, _ what: String) -> String {
    guard operands.count > index else { fail("text-boxes \(command): thiếu \(what)", 2) }
    return operands[index]
}

switch command {
case "list":
    var order: [String] = []
    var counts: [String: Int] = [:]
    for box in textBoxes(in: app) {
        var size = CGSize.zero
        if let raw = value(box.element, "AXSize") {
            AXValueGetValue(raw as! AXValue, .cgSize, &size)
        }
        let label = cut(box.labels.first ?? "", to: options.contains("--short") ? 14 : 60)
        let identifier =
            options.contains("--short") || box.identifier.isEmpty ? "" : " #" + box.identifier
        let line = [
            box.isEditable ? "edit" : "read", box.kind, label + identifier, box.place,
            "\(Int(size.width))×\(Int(size.height))", cut(box.webClass, to: 60),
        ].map { $0.isEmpty ? "-" : $0 }.joined(separator: "\t")
        if counts[line] == nil { order.append(line) }
        counts[line, default: 0] += 1
    }
    for line in order { print(line + "\t×\(counts[line]!)") }
case "menus", "menu":
    guard let raw = value(app, "AXMenuBar") else { fail("không đọc được thanh menu", 6) }
    let bar = raw as! Element
    if command == "menus" {
        let filter = try? operands.count > 1 ? Regex(operands[1]).ignoresCase() : nil
        visitMenus(bar) { item, path in
            if path.count > 1, filter == nil || path.last!.contains(filter!) {
                let isOn = (value(item, "AXEnabled") as? Bool) ?? false
                print(
                    "\(isOn ? "on " : "off") \(cut(path.joined(separator: ">"), to: 110)) \(shortcut(of: item))"
                )
            }
            return false
        }
    } else {
        let wanted = operand(1, "đường tới lệnh").split(separator: ">").map { plain(String($0)) }
        var result = "không có lệnh \(operands[1])"
        let isDone = visitMenus(bar) { item, path in
            guard path.map(plain) == wanted else { return false }
            guard (value(item, "AXEnabled") as? Bool) ?? false else {
                result = "lệnh đang mờ: \(operands[1])"
                return false
            }
            // A command that opens a dialog answers late: its reply says nothing about the press.
            AXUIElementPerformAction(item, "AXPress" as CFString)
            return true
        }
        guard isDone else { fail(result, 6) }
    }
case "button":
    let wanted = plain(operand(1, "tên nút"))
    let roles: Set<String> = [
        "AXButton", "AXMenuButton", "AXRadioButton", "AXCheckBox", "AXPopUpButton",
    ]
    var queue = elements(app, "AXWindows")
    var visited = 0
    while !queue.isEmpty, visited < 5000 {
        let element = queue.removeFirst()
        visited += 1
        let names = ["AXTitle", "AXDescription", "AXIdentifier", "AXHelp"].map {
            plain(string(element, $0))
        }
        if roles.contains(string(element, "AXRole")), names.contains(wanted) {
            AXUIElementPerformAction(element, "AXPress" as CFString)
            exit(0)
        }
        queue += elements(element, "AXChildren").prefix(80)
    }
    fail("không có nút \(operands[1])", 6)
case "focus":
    let wantedKind = operand(1, "loại ô")
    let label = operand(2, "nhãn ô")
    let number = operands.count > 3 ? Int(operands[3]) ?? 1 : 1
    let matches = textBoxes(in: app, everyRow: true).filter {
        $0.matches(kind: wantedKind, label: label) && $0.isEditable
    }
    guard matches.count >= number, number > 0 else {
        fail("không có ô \(wantedKind) «\(label)»", 6)
    }
    let wanted = matches[number - 1].element
    AXUIElementSetAttributeValue(wanted, "AXFocused" as CFString, kCFBooleanTrue)
    if !hasFocus(wanted, in: app) {
        click(wanted)
        guard hasFocus(wanted, in: app) else { fail("con trỏ không sang được ô «\(label)»", 6) }
    }
case "set":
    guard let box = focusedBox(of: app), box.isEditable else { fail("không có ô nào để điền", 5) }
    AXUIElementSetAttributeValue(box.element, "AXValue" as CFString, operand(1, "chữ") as CFString)
case "row":
    let wanted = operand(1, "chữ của dòng")
    let boxes = textBoxes(in: app, everyRow: true).filter {
        string($0.element, "AXValue") == wanted
    }
    guard var row = boxes.first?.element else { fail("không dòng nào giữ đúng «\(wanted)»", 6) }
    while string(row, "AXRole") != "AXRow", let parent = value(row, "AXParent") {
        row = parent as! Element
    }
    var list = row
    while string(list, "AXRole") != "AXOutline", string(list, "AXRole") != "AXTable",
        let parent = value(list, "AXParent")
    {
        list = parent as! Element
    }
    AXUIElementSetAttributeValue(list, "AXFocused" as CFString, kCFBooleanTrue)
    usleep(300_000)
    AXUIElementSetAttributeValue(list, "AXSelectedRows" as CFString, [row] as CFArray)
    usleep(400_000)
    let selected = elements(list, "AXSelectedRows")
    guard selected.count == 1, CFEqual(selected[0], row) else { fail("không chọn được dòng đó", 6) }
case "focused":
    guard let box = focusedBox(of: app) else { fail("không có ô nào đang nhận phím", 5) }
    let count =
        textAndCompletion(of: box).map { content in
            let ends = CharacterSet.whitespacesAndNewlines.union(
                CharacterSet(charactersIn: "\u{200B}\u{FEFF}"))
            return "\(content.text.trimmingCharacters(in: ends).count)"
        } ?? "?"
    print(
        [
            box.kind, cut(box.labels.first ?? "", to: 40), cut(box.identifier, to: 60),
            box.isEditable ? "edit" : "read", count,
        ].map { $0.isEmpty ? "-" : $0 }.joined(separator: "\t"))
case "text", "completion":
    guard let box = focusedBox(of: app), let content = textAndCompletion(of: box) else {
        fail("không đọc được chữ của ô đang nhận phím", 5)
    }
    print(command == "text" ? content.text : content.completion, terminator: "")
case "title":
    guard let window = frontWindow(of: app) else { fail("không có cửa sổ", 5) }
    print(string(window, "AXTitle"))
case "window":
    let all =
        CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
        as? [[String: Any]] ?? []
    let window = all.first {
        $0[kCGWindowOwnerPID as String] as? pid_t == running.processIdentifier
            && $0[kCGWindowLayer as String] as? Int == 0
    }
    guard let number = window?[kCGWindowNumber as String] as? Int else {
        fail("không có cửa sổ", 5)
    }
    print(number)
case "holds":
    let wanted = operand(1, "chữ cần tìm")
    var queue = elements(app, "AXWindows")
    var index = 0
    while index < queue.count, index < 7000 {
        let element = queue[index]
        index += 1
        if ["AXValue", "AXTitle"].contains(where: { string(element, $0).contains(wanted) }) {
            exit(0)
        }
        queue += elements(element, "AXChildren")
    }
    exit(5)
case "esc":
    for isDown in [true, false] {
        CGEvent(keyboardEventSource: nil, virtualKey: 53, keyDown: isDown)?
            .postToPid(running.processIdentifier)
        usleep(30_000)
    }
case "close":
    guard let window = frontWindow(of: app), let button = value(window, "AXCloseButton") else {
        fail("không có cửa sổ để đóng", 6)
    }
    AXUIElementPerformAction(button as! Element, "AXPress" as CFString)
case "quit":
    guard candidates.map({ $0.terminate() }).allSatisfy({ $0 }) else {
        fail("app không nhận lời đòi thoát", 6)
    }
default:
    fail("text-boxes: không có lệnh \(command)", 2)
}
