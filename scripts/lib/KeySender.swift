// Posts the keys of a string as synthetic CGEvents at kCGHIDEventTap, in the order Apple documents
// for CGEventCreateKeyboardEvent (not checked against a recording of a real keyboard): every
// modifier (Shift for a capital letter, ⌘ ⌥ ⌃ for a shortcut) is its own flagsChanged press and
// release around the main key, each key goes down and comes up, every event carries the time it
// was posted, and the pause between keys is the one asked for. All keys and shortcuts of the
// typing self test go through this tool (docs/internal/Compatibility.md 4.2).
//
// A posted key is not a keyboard key: no HID device stands behind it, a held key does not
// repeat, two keys never overlap, and kCGEventSourceUnixProcessID carries this tool's PID, so an
// app or an event tap can tell it apart. Apple's documentation does not call the two equivalent;
// record-keyboard.sh records the same keys from both for a field-by-field comparison.
//
// Usage: key-sender --keys STRING --delay MS [--jitter MS] [--word-pause MS] [--hold MS]
//                   [--switch-cmd CMD] [--window N] [--trace FILE] [--log FILE] [--dry-run]
//   --keys: characters a-z A-Z 0-9 space and , . ? ! ' - ; : / ( ) " = @ # $ % & * _ + [ ] < > ` ~ \ |
//     (US layout; a character that needs Shift is sent with a Shift press), the marks ⌫ (Delete)
//     ← ⇱ (⇧⌥←) ↩ ⇥ ↑ → ␗ (⌃W) ␕ (⌃U) ⇄, and tokens in braces:
//       {mods+key}  mods any of cmd opt shift ctrl joined by +; key one character above, a name
//                   (return tab space esc delete fwddelete left right up down home end pgup pgdn)
//                   or kc:N (a virtual key code): {cmd+a} {opt+delete} {esc} {ctrl+shift+kc:50}
//       {ctrl}      that modifier on its own, down and up; also {cmd} {opt} {shift}
//       {wait:MS}   MS ms more before the next key
//       {appswitch} ⌘⇥ to the previous app, then ⌘⇥ back to this one
//     ⇄ runs --switch-cmd with /bin/zsh -c and waits for it.
//   --delay: pause between two keys in ms, at least 1 (keys posted with no pause are lost,
//     docs/internal/Compatibility.md 4.2). --jitter: ± a random whole number of ms per key.
//     --word-pause: extra pause after a space. The pause runs from when the key before went down.
//   --hold: how long a key stays down (default 80); it comes up before the next key goes down,
//     so a short pause shortens it (keys never overlap).
//   --trace: the measured gap in ms between two keys that went down, one per line.
//   --log: appends a line per key as it goes down, also when the keys stop early: the time of the
//     post (uptime ns), a TAB, the key as written in --keys. An app gets a stamp some ms later.
//   --dry-run: prints every planned event and posts nothing.
//   --window: window number N (a window's AppleScript `id` in AppKit apps) must be the front window
//     of the app in front right before every key.
// Exit: 2 no Accessibility permission, 3 the frontmost app changed (the message names
// the app now in front; checked before the first key, before every shortcut with ⌘ ⌥ or ⌃, and every 8 keys) or, with --window, its front window did,
// 5 --switch-cmd failed or ⇄ without it, 6 {appswitch} did not leave the app, 64 bad input. Keys
// and modifiers still down when it stops (an error, SIGINT, SIGTERM) are released first.
import AppKit
import ApplicationServices
import Carbon.HIToolbox

// MARK: Keys held down

let source = CGEventSource(stateID: .hidSystemState)
/// Modifiers and keys posted down and not yet up, released when the tool stops early.
nonisolated(unsafe) var heldModifiers: [Modifier] = []
nonisolated(unsafe) var heldKey: Stroke?
let postLock = NSLock()

func flags(for modifiers: [Modifier]) -> CGEventFlags {
    // Non-coalesced, as on every event of a keyboard (IOLLEvent.h, NX_NONCOALSESCEDMASK).
    modifiers.reduce(CGEventFlags(rawValue: 0x100)) { $0.union($1.flags) }
}

/// Posts one key event at `deadline` (mach time; 0: now) and returns when it went out. The event is
/// made before the wait: making the first one takes milliseconds, which would delay the post.
@discardableResult
func post(code: Int, down: Bool, flags: CGEventFlags, at deadline: UInt64 = 0) -> UInt64 {
    guard
        let event = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(code), keyDown: down)
    else { return mach_absolute_time() }
    // A modifier's key code makes a flagsChanged event; set the flags in full so the state does
    // not depend on what the HID system believes is down.
    event.flags = flags
    wait(until: deadline)
    let posted = mach_absolute_time()
    // The time of posting, as a keyboard stamps the time of the key: left unset, the event gets a
    // later time on the way to the app, and keys sent evenly reach the input method
    // (`NSEvent.timestamp`) with gaps the sender never made.
    event.timestamp = clock_gettime_nsec_np(CLOCK_UPTIME_RAW)
    // No keyboardSetUnicodeString: an event carrying its own string reaches the app without going
    // through the input method. The characters come from the key code and the keyboard layout.
    event.post(tap: .cghidEventTap)
    return posted
}

func pressModifier(_ modifier: Modifier) {
    postLock.lock()
    defer { postLock.unlock() }
    heldModifiers.append(modifier)
    post(code: modifier.code, down: true, flags: flags(for: heldModifiers))
}

func releaseModifier(_ modifier: Modifier) {
    postLock.lock()
    defer { postLock.unlock() }
    heldModifiers.removeAll { $0 == modifier }
    post(code: modifier.code, down: false, flags: flags(for: heldModifiers))
}

func pressKey(_ stroke: Stroke, at deadline: UInt64) -> UInt64 {
    postLock.lock()
    defer { postLock.unlock() }
    heldKey = stroke
    return post(
        code: stroke.code, down: true, flags: flags(for: heldModifiers).union(stroke.keyFlags),
        at: deadline)
}

func releaseKey(_ stroke: Stroke) {
    postLock.lock()
    defer { postLock.unlock() }
    heldKey = nil
    post(code: stroke.code, down: false, flags: flags(for: heldModifiers).union(stroke.keyFlags))
}

func releaseHeld() {
    postLock.lock()
    defer { postLock.unlock() }
    if let key = heldKey {
        post(code: key.code, down: false, flags: flags(for: heldModifiers).union(key.keyFlags))
        heldKey = nil
    }
    while let modifier = heldModifiers.popLast() {
        post(code: modifier.code, down: false, flags: flags(for: heldModifiers))
    }
}

func fail(_ message: String, status: Int32) -> Never {
    releaseHeld()
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(status)
}

// MARK: Keys

enum Modifier: String, CaseIterable {
    case ctrl, opt, shift, cmd

    var code: Int {
        switch self {
        case .ctrl: kVK_Control
        case .opt: kVK_Option
        case .shift: kVK_Shift
        case .cmd: kVK_Command
        }
    }

    /// The device-independent flag and the left-hand key's device flag (IOLLEvent.h,
    /// NX_DEVICEL*KEYMASK): a keyboard's left modifier sets both.
    var flags: CGEventFlags {
        switch self {
        case .ctrl: [.maskControl, CGEventFlags(rawValue: 0x01)]
        case .opt: [.maskAlternate, CGEventFlags(rawValue: 0x20)]
        case .shift: [.maskShift, CGEventFlags(rawValue: 0x02)]
        case .cmd: [.maskCommand, CGEventFlags(rawValue: 0x08)]
        }
    }
}

struct Stroke {
    let code: Int
    var modifiers: [Modifier]
    /// Flags a keyboard sets on this key itself: arrows are on the numeric pad and need Fn on a
    /// laptop keyboard, Home, End, Page Up, Page Down and Forward Delete need Fn.
    var keyFlags: CGEventFlags = []
    let label: String
    /// The key is this modifier, pressed on its own.
    var alone: Modifier?
}

enum Step {
    case stroke(Stroke)
    case wait(Double)
    case switchSource
    case appSwitch
}

let letterCodes: [Character: Int] = [
    "a": kVK_ANSI_A, "b": kVK_ANSI_B, "c": kVK_ANSI_C, "d": kVK_ANSI_D, "e": kVK_ANSI_E,
    "f": kVK_ANSI_F, "g": kVK_ANSI_G, "h": kVK_ANSI_H, "i": kVK_ANSI_I, "j": kVK_ANSI_J,
    "k": kVK_ANSI_K, "l": kVK_ANSI_L, "m": kVK_ANSI_M, "n": kVK_ANSI_N, "o": kVK_ANSI_O,
    "p": kVK_ANSI_P, "q": kVK_ANSI_Q, "r": kVK_ANSI_R, "s": kVK_ANSI_S, "t": kVK_ANSI_T,
    "u": kVK_ANSI_U, "v": kVK_ANSI_V, "w": kVK_ANSI_W, "x": kVK_ANSI_X, "y": kVK_ANSI_Y,
    "z": kVK_ANSI_Z,
]
/// Digits and punctuation: key code and whether Shift is held on the US layout.
let symbolCodes: [Character: (code: Int, shifted: Bool)] = [
    "0": (kVK_ANSI_0, false), "1": (kVK_ANSI_1, false), "2": (kVK_ANSI_2, false),
    "3": (kVK_ANSI_3, false), "4": (kVK_ANSI_4, false), "5": (kVK_ANSI_5, false),
    "6": (kVK_ANSI_6, false), "7": (kVK_ANSI_7, false), "8": (kVK_ANSI_8, false),
    "9": (kVK_ANSI_9, false),
    " ": (kVK_Space, false), ",": (kVK_ANSI_Comma, false), ".": (kVK_ANSI_Period, false),
    "?": (kVK_ANSI_Slash, true), "!": (kVK_ANSI_1, true), "'": (kVK_ANSI_Quote, false),
    "-": (kVK_ANSI_Minus, false), ";": (kVK_ANSI_Semicolon, false),
    ":": (kVK_ANSI_Semicolon, true), "/": (kVK_ANSI_Slash, false),
    "(": (kVK_ANSI_9, true), ")": (kVK_ANSI_0, true), "\"": (kVK_ANSI_Quote, true),
    "=": (kVK_ANSI_Equal, false), "+": (kVK_ANSI_Equal, true), "@": (kVK_ANSI_2, true),
    "#": (kVK_ANSI_3, true), "$": (kVK_ANSI_4, true), "%": (kVK_ANSI_5, true),
    "&": (kVK_ANSI_7, true), "*": (kVK_ANSI_8, true), "_": (kVK_ANSI_Minus, true),
    "[": (kVK_ANSI_LeftBracket, false), "]": (kVK_ANSI_RightBracket, false),
    "<": (kVK_ANSI_Comma, true), ">": (kVK_ANSI_Period, true), "`": (kVK_ANSI_Grave, false),
    "~": (kVK_ANSI_Grave, true), "\\": (kVK_ANSI_Backslash, false), "|": (kVK_ANSI_Backslash, true),
]
let fn = CGEventFlags.maskSecondaryFn
let arrow: CGEventFlags = [.maskNumericPad, .maskSecondaryFn]
let namedKeys: [String: (code: Int, flags: CGEventFlags)] = [
    "return": (kVK_Return, []), "tab": (kVK_Tab, []), "space": (kVK_Space, []),
    "esc": (kVK_Escape, []), "delete": (kVK_Delete, []), "fwddelete": (kVK_ForwardDelete, fn),
    "left": (kVK_LeftArrow, arrow), "right": (kVK_RightArrow, arrow),
    "up": (kVK_UpArrow, arrow), "down": (kVK_DownArrow, arrow),
    "home": (kVK_Home, fn), "end": (kVK_End, fn), "pgup": (kVK_PageUp, fn),
    "pgdn": (kVK_PageDown, fn),
]
let marks: [Character: (name: String, modifiers: [Modifier])] = [
    "⌫": ("delete", []), "←": ("left", []), "⇱": ("left", [.shift, .opt]), "↩": ("return", []),
    "⇥": ("tab", []), "↑": ("up", []), "→": ("right", []),
]

func stroke(for character: Character) -> Stroke? {
    let label = String(character)
    if let mark = marks[character], let key = namedKeys[mark.name] {
        return Stroke(code: key.code, modifiers: mark.modifiers, keyFlags: key.flags, label: label)
    }
    if character == "␗" { return Stroke(code: kVK_ANSI_W, modifiers: [.ctrl], label: label) }
    if character == "␕" { return Stroke(code: kVK_ANSI_U, modifiers: [.ctrl], label: label) }
    if let code = letterCodes[Character(label.lowercased())], label.count == 1 {
        return Stroke(
            code: code, modifiers: label == label.lowercased() ? [] : [.shift], label: label)
    }
    if let entry = symbolCodes[character] {
        return Stroke(code: entry.code, modifiers: entry.shifted ? [.shift] : [], label: label)
    }
    return nil
}

/// `{cmd+a}`, `{opt+delete}`, `{ctrl+shift+kc:50}`, `{ctrl}`, `{wait:200}`, `{appswitch}`.
func step(forToken token: String) -> Step? {
    if token == "appswitch" { return .appSwitch }
    if let modifier = Modifier(rawValue: token) {
        return .stroke(
            Stroke(code: modifier.code, modifiers: [], label: "{\(token)}", alone: modifier))
    }
    if token.hasPrefix("wait:") {
        guard let ms = Double(token.dropFirst(5)), ms >= 0 else { return nil }
        return .wait(ms)
    }
    var parts = token.split(separator: "+", omittingEmptySubsequences: false).map(String.init)
    // "+" itself as the key: "{shift++}" splits into an empty last part.
    if token.hasSuffix("++") {
        parts.removeLast(2)
        parts.append("+")
    }
    guard let keyName = parts.popLast(), !keyName.isEmpty else { return nil }
    var modifiers: [Modifier] = []
    for part in parts {
        guard let modifier = Modifier(rawValue: part), !modifiers.contains(modifier) else {
            return nil
        }
        modifiers.append(modifier)
    }
    var result: Stroke
    if keyName.hasPrefix("kc:"), let code = Int(keyName.dropFirst(3)), (0...127).contains(code) {
        result = Stroke(code: code, modifiers: [], label: "{\(token)}")
    } else if let key = namedKeys[keyName] {
        result = Stroke(code: key.code, modifiers: [], keyFlags: key.flags, label: "{\(token)}")
    } else if keyName.count == 1, let single = stroke(for: Character(keyName)) {
        // The character's own Shift ("{cmd+?}") joins the modifiers written in the token.
        result = Stroke(code: single.code, modifiers: [], label: "{\(token)}")
        for modifier in single.modifiers where !modifiers.contains(modifier) {
            modifiers.append(modifier)
        }
    } else {
        return nil
    }
    result.modifiers = modifiers
    return .stroke(result)
}

func parseSteps(_ keys: String) -> [Step] {
    var steps: [Step] = []
    var rest = Substring(keys)
    while let character = rest.first {
        rest = rest.dropFirst()
        if character == "{" {
            guard let close = rest.firstIndex(of: "}") else {
                fail("unclosed { in --keys", status: 64)
            }
            let token = String(rest[..<close])
            guard let parsed = step(forToken: token) else {
                fail("unknown token {\(token)}", status: 64)
            }
            steps.append(parsed)
            rest = rest[rest.index(after: close)...]
        } else if character == "⇄" {
            steps.append(.switchSource)
        } else if let single = stroke(for: character) {
            steps.append(.stroke(single))
        } else {
            fail("no key code for the character \"\(character)\"", status: 64)
        }
    }
    return steps
}

// MARK: Options

struct Options {
    var keys = ""
    var delayMs = 0
    var jitterMs = 0
    var wordPauseMs = 0
    var holdMs = 80
    var dryRun = false
    var tracePath: String?
    var logPath: String?
    var switchCommand: String?
    var windowNumber: Int?
}

func parseOptions() -> Options {
    var options = Options()
    var arguments = Array(CommandLine.arguments.dropFirst())[...]
    func number(_ name: String) -> Int {
        guard let value = arguments.popFirst(), let n = Int(value), n >= 0 else {
            fail("\(name) needs a non-negative integer (ms)", status: 64)
        }
        return n
    }
    func text(_ name: String) -> String {
        guard let value = arguments.popFirst() else { fail("\(name) needs a value", status: 64) }
        return value
    }
    var delayGiven = false
    while let argument = arguments.popFirst() {
        switch argument {
        case "--keys": options.keys = text(argument)
        case "--delay":
            options.delayMs = number(argument)
            delayGiven = true
        case "--jitter": options.jitterMs = number(argument)
        case "--word-pause": options.wordPauseMs = number(argument)
        case "--hold": options.holdMs = number(argument)
        case "--dry-run": options.dryRun = true
        case "--trace": options.tracePath = text(argument)
        case "--log": options.logPath = text(argument)
        case "--switch-cmd": options.switchCommand = text(argument)
        case "--window": options.windowNumber = number(argument)
        case "-h", "--help":
            print(
                "usage: key-sender --keys STRING --delay MS [--jitter MS] [--word-pause MS] [--hold MS] [--switch-cmd CMD] [--window N] [--trace FILE] [--log FILE] [--dry-run]"
            )
            exit(0)
        default: fail("unknown argument \(argument)", status: 64)
        }
    }
    guard delayGiven, options.delayMs >= 1 else {
        fail("--delay needs at least 1 ms: keys posted with no pause are lost", status: 64)
    }
    return options
}

let options = parseOptions()
let steps = parseSteps(options.keys)
if steps.contains(where: { if case .switchSource = $0 { true } else { false } }),
    options.switchCommand == nil
{
    fail("⇄ needs --switch-cmd", status: 5)
}

/// The pause before each step that sends keys, in ms from when the key before went down:
/// --delay ± --jitter (never below 1), plus --word-pause after a space, plus {wait:…} before it.
func plannedPauses() -> [Double] {
    var pauses: [Double] = []
    var extra = 0.0
    var previousWasSpace = false
    for step in steps {
        switch step {
        case .wait(let ms):
            extra += ms
            pauses.append(0)
        case .stroke(let stroke):
            var pause = options.delayMs
            if options.jitterMs > 0 {
                pause += Int.random(in: -options.jitterMs...options.jitterMs)
            }
            var total = Double(max(pause, 1)) + extra
            if previousWasSpace { total += Double(options.wordPauseMs) }
            pauses.append(total)
            extra = 0
            previousWasSpace = stroke.code == kVK_Space && stroke.modifiers.isEmpty
        case .switchSource, .appSwitch:
            pauses.append(Double(options.delayMs) + extra)
            extra = 0
            previousWasSpace = false
        }
    }
    return pauses
}

let pauses = plannedPauses()
/// The pause after step `index` until the next key goes down: the next stroke's pause, or the
/// delay after the last one.
func pauseAfter(_ index: Int) -> Double {
    // A stroke's planned pause already holds the {wait:…} before it.
    for next in (index + 1)..<steps.count {
        if case .wait = steps[next] { continue }
        return pauses[next]
    }
    return Double(max(options.delayMs, options.holdMs + 40))
}

/// When each part of a stroke happens, in ms from its main key going down: modifiers go down
/// before it, the key comes up after --hold, the modifiers last. A short pause before or after
/// squeezes these so the previous key is fully up before the next one's modifiers go down.
struct Timing {
    let modifierLead: Double
    let keyUp: Double
    let modifierUp: Double
}
func timing(of stroke: Stroke, pauseBefore: Double, pauseAfter: Double, first: Bool) -> Timing {
    let lead = stroke.modifiers.isEmpty ? 0 : min(30, first ? 30 : 0.45 * pauseBefore)
    if stroke.modifiers.isEmpty {
        return Timing(
            modifierLead: 0, keyUp: min(Double(options.holdMs), 0.5 * pauseAfter), modifierUp: 0)
    }
    let keyUp = min(Double(options.holdMs), 0.3 * pauseAfter)
    return Timing(modifierLead: lead, keyUp: keyUp, modifierUp: min(keyUp + 15, 0.45 * pauseAfter))
}

if options.dryRun {
    var at = 0.0
    var first = true
    for (index, step) in steps.enumerated() {
        switch step {
        case .wait: continue
        case .switchSource:
            at += pauses[index]
            print("at=\(at) ms ⇄ run --switch-cmd")
        case .appSwitch:
            at += pauses[index]
            print("at=\(at) ms {appswitch}")
        case .stroke(let stroke):
            if !first { at += pauses[index] }
            let t = timing(
                of: stroke, pauseBefore: pauses[index], pauseAfter: pauseAfter(index), first: first)
            first = false
            let mods = stroke.modifiers.map(\.rawValue).joined(separator: "+")
            print(
                "at=\(at) ms key=\(stroke.label) code=\(stroke.code) mods=\(mods.isEmpty ? "-" : mods) "
                    + "keyFlags=0x\(String(stroke.keyFlags.rawValue, radix: 16)) modsDown=-\(t.modifierLead) "
                    + "up=+\(t.keyUp) modsUp=+\(t.modifierUp)")
        }
    }
    exit(0)
}

guard AXIsProcessTrusted() else {
    fail(
        "no Accessibility permission for this process: CGEventPost would drop every key", status: 2)
}

// MARK: Posting

// SIGINT, SIGTERM: release what is down, then stop, so no ⌘ stays pressed for the user.
let signalQueue = DispatchQueue(label: "key-sender.signals")
let signalSources = [SIGINT, SIGTERM].map { number in
    signal(number, SIG_IGN)
    let source = DispatchSource.makeSignalSource(signal: number, queue: signalQueue)
    source.setEventHandler {
        releaseHeld()
        exit(128 + number)
    }
    source.resume()
    return source
}

/// The frontmost application's pid. NSWorkspace updates frontmostApplication from
/// notifications delivered on the run loop, which a command-line tool never runs on its
/// own, so pending ones are handled first. The system-wide AX focused application is not
/// used: it fails with kAXErrorCannotComplete on macOS 27.2.
func frontmostApplicationPid() -> pid_t? {
    RunLoop.current.run(mode: .default, before: Date())
    return NSWorkspace.shared.frontmostApplication?.processIdentifier
}

/// The window number of the frontmost ordinary (layer 0) on-screen window of `pid`. A sheet or a
/// dialog of the app is such a window too, so one in front is not the test window. The number is the
/// one AppKit scripting gives as a window's `id`.
func frontWindowNumber(of pid: pid_t) -> Int? {
    let windows =
        CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
        as? [[String: Any]] ?? []
    let front = windows.first {
        ($0[kCGWindowOwnerPID as String] as? Int).map(pid_t.init) == pid
            && ($0[kCGWindowLayer as String] as? Int) == 0
    }
    return front?[kCGWindowNumber as String] as? Int
}

var timebase = mach_timebase_info_data_t()
mach_timebase_info(&timebase)
func machTicks(milliseconds: Double) -> UInt64 {
    UInt64(max(milliseconds, 0) * 1_000_000 * Double(timebase.denom) / Double(timebase.numer))
}
func milliseconds(from start: UInt64, to end: UInt64) -> Double {
    Double(end - start) * Double(timebase.numer) / Double(timebase.denom) / 1_000_000
}

/// Returns at `deadline`. A sleep alone was measured to wake late by a share of its
/// length, so it sleeps through the first 80 % of the wait and spins the rest.
func wait(until deadline: UInt64) {
    let now = mach_absolute_time()
    guard deadline > now else { return }
    let spin = max(machTicks(milliseconds: 1), (deadline - now) / 5)
    if deadline - now > spin { mach_wait_until(deadline - spin) }
    while mach_absolute_time() < deadline {}
}

let postedLog: FileHandle? = options.logPath.map { path in
    if !FileManager.default.fileExists(atPath: path) {
        FileManager.default.createFile(atPath: path, contents: nil)
    }
    guard let handle = FileHandle(forWritingAtPath: path) else {
        fail("cannot write \(path)", status: 1)
    }
    handle.seekToEndOfFile()
    return handle
}
func logPosted(_ stroke: Stroke, at posted: UInt64) {
    let uptime = UInt64(milliseconds(from: 0, to: posted) * 1_000_000)
    postedLog?.write(Data("\(uptime)\t\(stroke.label)\n".utf8))
}

/// Presses the stroke whose main key goes down at `down`, then lets it up. Returns when the
/// key went down.
@discardableResult
func send(_ stroke: Stroke, down: UInt64, timing: Timing) -> UInt64 {
    if let modifier = stroke.alone {
        wait(until: down)
        let posted = mach_absolute_time()
        pressModifier(modifier)
        logPosted(stroke, at: posted)
        wait(until: posted + machTicks(milliseconds: timing.keyUp))
        releaseModifier(modifier)
        return posted
    }
    if !stroke.modifiers.isEmpty {
        wait(until: down - min(down, machTicks(milliseconds: timing.modifierLead)))
        for modifier in stroke.modifiers { pressModifier(modifier) }
    }
    let posted = pressKey(stroke, at: down)
    logPosted(stroke, at: posted)
    wait(until: posted + machTicks(milliseconds: timing.keyUp))
    releaseKey(stroke)
    if !stroke.modifiers.isEmpty {
        wait(until: posted + machTicks(milliseconds: timing.modifierUp))
        for modifier in stroke.modifiers.reversed() { releaseModifier(modifier) }
    }
    return posted
}

func runSwitchCommand() {
    guard let command = options.switchCommand else { fail("⇄ needs --switch-cmd", status: 5) }
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/bin/zsh")
    process.arguments = ["-c", command]
    do { try process.run() } catch { fail("--switch-cmd did not start: \(error)", status: 5) }
    process.waitUntilExit()
    if process.terminationStatus != 0 {
        fail("--switch-cmd exited with \(process.terminationStatus)", status: 5)
    }
}

/// ⌘⇥ away and back, at a person's pace, checking each move took.
func appSwitch(from startPid: pid_t?) {
    let tab = Stroke(code: kVK_Tab, modifiers: [.cmd], label: "{appswitch}")
    let move = Timing(modifierLead: 40, keyUp: 60, modifierUp: 90)
    send(tab, down: mach_absolute_time() + machTicks(milliseconds: 40), timing: move)
    wait(until: mach_absolute_time() + machTicks(milliseconds: 700))
    if frontmostApplicationPid() == startPid {
        fail("{appswitch}: ⌘⇥ did not leave the app", status: 6)
    }
    send(tab, down: mach_absolute_time() + machTicks(milliseconds: 40), timing: move)
    wait(until: mach_absolute_time() + machTicks(milliseconds: 700))
    if frontmostApplicationPid() != startPid {
        fail("frontmost changed: {appswitch} did not come back", status: 3)
    }
}

let startPid = frontmostApplicationPid()
/// Why the keys must stop, or nil while they may go on: the app in front is still the one that was
/// there at the start and, with --window, its front window is still that window.
func frontChange() -> String? {
    guard frontmostApplicationPid() == startPid else {
        let front = NSWorkspace.shared.frontmostApplication
        return "frontmost changed to \(front?.bundleIdentifier ?? front?.localizedName ?? "?")"
    }
    guard let number = options.windowNumber, let startPid else { return nil }
    return frontWindowNumber(of: startPid) == number ? nil : "front window is not window \(number)"
}
// Each key waits its pause from when the key before it went down, not from a fixed start: a key
// posted late (the first post is slow) must not make the next ones go in a burst to catch up, so
// a gap is never shorter than the one asked for.
var downTimes: [UInt64] = []
var lastDown: UInt64?
var strokesSinceCheck = 0
for (index, step) in steps.enumerated() {
    switch step {
    case .wait:
        continue
    case .switchSource:
        if let lastDown { wait(until: lastDown + machTicks(milliseconds: pauses[index])) }
        runSwitchCommand()
        if let change = frontChange() { fail(change, status: 3) }
        lastDown = mach_absolute_time()
    case .appSwitch:
        if let lastDown { wait(until: lastDown + machTicks(milliseconds: pauses[index])) }
        appSwitch(from: startPid)
        if let change = frontChange() { fail(change, status: 3) }
        lastDown = mach_absolute_time()
    case .stroke(let stroke):
        let shortcut = stroke.alone != nil || stroke.modifiers.contains { $0 != .shift }
        if downTimes.isEmpty || shortcut || strokesSinceCheck >= 8 {
            if let change = frontChange() { fail(change, status: 3) }
            strokesSinceCheck = 0
        }
        strokesSinceCheck += 1
        let first = lastDown == nil
        let pause = pauses[index]
        let t = timing(of: stroke, pauseBefore: pause, pauseAfter: pauseAfter(index), first: first)
        let down =
            (lastDown.map { $0 + machTicks(milliseconds: pause) } ?? mach_absolute_time())
            + (first ? machTicks(milliseconds: t.modifierLead) : 0)
        if options.windowNumber != nil {
            // Checked 1 ms before the stroke's first event, not before the pause: a window that came to the
            // front during the pause gets no key. A check takes about 0.3 ms.
            let firstEvent =
                stroke.modifiers.isEmpty
                ? down : down - min(down, machTicks(milliseconds: t.modifierLead))
            wait(until: firstEvent - min(firstEvent, machTicks(milliseconds: 1)))
            if let change = frontChange() { fail(change, status: 3) }
        }
        let posted = send(stroke, down: max(down, mach_absolute_time()), timing: t)
        downTimes.append(posted)
        lastDown = posted
    }
}

if let tracePath = options.tracePath {
    let lines = zip(downTimes.dropFirst(), downTimes)
        .map { String(format: "%.3f\n", milliseconds(from: $1, to: $0)) }.joined()
    do { try lines.write(toFile: tracePath, atomically: true, encoding: .utf8) } catch {
        fail("cannot write \(tracePath): \(error)", status: 1)
    }
}
_ = signalSources
