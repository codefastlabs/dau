// Posts the keys of a string as CGEvents with a timed pause between them, so the gap between keys
// is the one asked for. System Events sends keys no closer than about 10 ms apart
// (docs/internal/Compatibility.md 5.5).
//
// Usage: key-sender --keys STRING --delay MS --jitter MS --word-pause MS [--trace FILE] [--dry-run]
//   Characters: a-z A-Z 0-9 space , . ? ! ' - ; : / ( ) "  and the marks ⌫ ← ⇱ (⇧⌥←) ↩ ⇥ (Tab; run.sh
//   limits it to the terminal and code editor cells), and for the terminal only: ↑ up arrow,
//   → right arrow, ␗ ⌃W, ␕ ⌃U.
//   ⇄ and any other character: exit 64, nothing posted.
//   --trace writes the measured gap between two posted keys to FILE, in ms, one per line.
//   --dry-run prints key code, flags and planned offset per key and posts nothing.
// Exit: 2 no Accessibility permission, 3 the frontmost app changed, 64 bad input.
import ApplicationServices
import Carbon.HIToolbox
import AppKit

struct Key {
    let code: Int
    let flags: CGEventFlags
    let character: String?
}

func fail(_ message: String, status: Int32) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(status)
}

let letterCodes: [Character: Int] = [
    "a": kVK_ANSI_A, "b": kVK_ANSI_B, "c": kVK_ANSI_C, "d": kVK_ANSI_D, "e": kVK_ANSI_E,
    "f": kVK_ANSI_F, "g": kVK_ANSI_G, "h": kVK_ANSI_H, "i": kVK_ANSI_I, "j": kVK_ANSI_J,
    "k": kVK_ANSI_K, "l": kVK_ANSI_L, "m": kVK_ANSI_M, "n": kVK_ANSI_N, "o": kVK_ANSI_O,
    "p": kVK_ANSI_P, "q": kVK_ANSI_Q, "r": kVK_ANSI_R, "s": kVK_ANSI_S, "t": kVK_ANSI_T,
    "u": kVK_ANSI_U, "v": kVK_ANSI_V, "w": kVK_ANSI_W, "x": kVK_ANSI_X, "y": kVK_ANSI_Y,
    "z": kVK_ANSI_Z,
]
let digitCodes: [Character: Int] = [
    "0": kVK_ANSI_0, "1": kVK_ANSI_1, "2": kVK_ANSI_2, "3": kVK_ANSI_3, "4": kVK_ANSI_4,
    "5": kVK_ANSI_5, "6": kVK_ANSI_6, "7": kVK_ANSI_7, "8": kVK_ANSI_8, "9": kVK_ANSI_9,
]
/// Punctuation: key code and whether Shift is held on the US layout.
let punctuationCodes: [Character: (code: Int, shifted: Bool)] = [
    " ": (kVK_Space, false), ",": (kVK_ANSI_Comma, false), ".": (kVK_ANSI_Period, false),
    "?": (kVK_ANSI_Slash, true), "!": (kVK_ANSI_1, true), "'": (kVK_ANSI_Quote, false),
    "-": (kVK_ANSI_Minus, false), ";": (kVK_ANSI_Semicolon, false),
    ":": (kVK_ANSI_Semicolon, true), "/": (kVK_ANSI_Slash, false),
    "(": (kVK_ANSI_9, true), ")": (kVK_ANSI_0, true), "\"": (kVK_ANSI_Quote, true), "=": (kVK_ANSI_Equal, false),
]

func key(for character: Character) -> Key? {
    switch character {
    case "⌫": return Key(code: kVK_Delete, flags: [], character: nil)
    case "←": return Key(code: kVK_LeftArrow, flags: [], character: nil)
    case "⇱": return Key(code: kVK_LeftArrow, flags: [.maskShift, .maskAlternate], character: nil)
    case "↩": return Key(code: kVK_Return, flags: [], character: nil)
    case "⇥": return Key(code: kVK_Tab, flags: [], character: nil)
    case "↑": return Key(code: kVK_UpArrow, flags: [], character: nil)
    case "→": return Key(code: kVK_RightArrow, flags: [], character: nil)
    case "␗": return Key(code: kVK_ANSI_W, flags: .maskControl, character: nil)
    case "␕": return Key(code: kVK_ANSI_U, flags: .maskControl, character: nil)
    default: break
    }
    let text = String(character)
    if let code = letterCodes[Character(text.lowercased())], text.count == 1 {
        return Key(code: code, flags: text == text.lowercased() ? [] : .maskShift, character: text)
    }
    if let code = digitCodes[character] { return Key(code: code, flags: [], character: text) }
    if let entry = punctuationCodes[character] {
        return Key(code: entry.code, flags: entry.shifted ? .maskShift : [], character: text)
    }
    return nil
}

struct Options {
    var keys = ""
    var delayMs = 0
    var jitterMs = 0
    var wordPauseMs = 0
    var dryRun = false
    var tracePath: String?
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
    while let argument = arguments.popFirst() {
        switch argument {
        case "--keys":
            guard let value = arguments.popFirst() else { fail("--keys needs a string", status: 64) }
            options.keys = value
        case "--delay": options.delayMs = number(argument)
        case "--jitter": options.jitterMs = number(argument)
        case "--word-pause": options.wordPauseMs = number(argument)
        case "--dry-run": options.dryRun = true
        case "--trace":
            guard let value = arguments.popFirst() else { fail("--trace needs a file", status: 64) }
            options.tracePath = value
        case "-h", "--help":
            print("usage: key-sender --keys STRING --delay MS --jitter MS --word-pause MS [--trace FILE] [--dry-run]")
            exit(0)
        default: fail("unknown argument \(argument)", status: 64)
        }
    }
    return options
}

let options = parseOptions()

var keys: [Key] = []
for character in options.keys {
    if character == "⇄" { fail("⇄ is not supported by key-sender", status: 64) }
    guard let mapped = key(for: character) else {
        fail("no key code for the character \"\(character)\"", status: 64)
    }
    keys.append(mapped)
}

/// Milliseconds from the start at which each key is posted: the pause before key i is the
/// delay (plus or minus jitter, never below 0), plus the word pause after a space.
func plannedOffsetsMs() -> [Double] {
    var offsets: [Double] = []
    var elapsed = 0.0
    let characters = Array(options.keys)
    for index in characters.indices {
        if index > 0 {
            var pause = options.delayMs
            if options.jitterMs > 0 { pause += Int.random(in: -options.jitterMs...options.jitterMs) }
            elapsed += Double(max(pause, 0))
            if characters[index - 1] == " " { elapsed += Double(options.wordPauseMs) }
        }
        offsets.append(elapsed)
    }
    return offsets
}

let offsetsMs = plannedOffsetsMs()

if options.dryRun {
    for (key, offset) in zip(keys, offsetsMs) {
        print("code=\(key.code) flags=0x\(String(key.flags.rawValue, radix: 16)) char=\(key.character ?? "-") at=\(offset) ms")
    }
    exit(0)
}

guard AXIsProcessTrusted() else {
    fail("no Accessibility permission for this process: CGEventPost would drop every key", status: 2)
}

/// The frontmost application's pid. NSWorkspace updates frontmostApplication from
/// notifications delivered on the run loop, which a command-line tool never runs on its
/// own, so pending ones are handled first. The system-wide AX focused application is not
/// used: it fails with kAXErrorCannotComplete on macOS 27.2.
func frontmostApplicationPid() -> pid_t? {
    RunLoop.current.run(mode: .default, before: Date())
    return NSWorkspace.shared.frontmostApplication?.processIdentifier
}

var timebase = mach_timebase_info_data_t()
mach_timebase_info(&timebase)
func machTicks(milliseconds: Double) -> UInt64 {
    UInt64(milliseconds * 1_000_000 * Double(timebase.denom) / Double(timebase.numer))
}

let source = CGEventSource(stateID: .hidSystemState)
func post(_ key: Key) {
    for keyDown in [true, false] {
        guard let event = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(key.code), keyDown: keyDown) else {
            continue
        }
        // Set on both events, also when empty, so no modifier of the real keyboard leaks in.
        event.flags = key.flags
        // The time of posting, as a keyboard stamps the time of the key: left unset, the
        // event gets a later time on the way to the app, and keys sent evenly reach the input
        // method (`NSEvent.timestamp`) with gaps the sender never made.
        event.timestamp = clock_gettime_nsec_np(CLOCK_UPTIME_RAW)
        // No keyboardSetUnicodeString: an event carrying its own string reaches the app
        // without going through the input method. The characters come from the key code
        // and the keyboard layout, as for a real key.
        event.post(tap: .cghidEventTap)
    }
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

let startPid = frontmostApplicationPid()
// Each key waits its pause from when the key before it was posted, not from a fixed start:
// a key posted late (the first post is slow) must not make the next ones go in a burst to
// catch up, so a gap is never shorter than the one asked for.
var postTimes: [UInt64] = []
for (index, key) in keys.enumerated() {
    if index % 8 == 0, index > 0, frontmostApplicationPid() != startPid {
        fail("frontmost changed", status: 3)
    }
    if let previousPost = postTimes.last {
        wait(until: previousPost + machTicks(milliseconds: offsetsMs[index] - offsetsMs[index - 1]))
    }
    postTimes.append(mach_absolute_time())
    post(key)
}

if let tracePath = options.tracePath {
    let gapsMs = zip(postTimes.dropFirst(), postTimes).map {
        Double($0 - $1) * Double(timebase.numer) / Double(timebase.denom) / 1_000_000
    }
    let lines = gapsMs.map { String(format: "%.3f\n", $0) }.joined()
    do { try lines.write(toFile: tracePath, atomically: true, encoding: .utf8) }
    catch { fail("cannot write \(tracePath): \(error)", status: 1) }
}
