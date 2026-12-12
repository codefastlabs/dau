// Records the keyboard events another process posts, as the apps would receive them, and keeps
// them from reaching any app: an active event tap at the session level drops every key event of
// that process after writing it down. Used to check what key-sender (or System Events) really
// posts: order, type, key code, flags and time stamp of every event.
//
// Usage: key-event-recorder --out FILE [--source-pid PID] -- COMMAND [ARGUMENT...]
//   Runs COMMAND and records the key events posted by it, or by PID when given (System Events
//   posts the keys of `osascript … keystroke`, not osascript itself). Stops when COMMAND exits.
//   FILE: one line per event, tab-separated: type (down, up, flags), key code, flags in hex,
//   time stamp in ns, gap since the event before in ms, autorepeat.
// Exit: COMMAND's status; 2 the tap could not be created (no Accessibility permission): nothing
// was run, so no key could reach an app.
import CoreGraphics
import Foundation

func fail(_ message: String, status: Int32) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(status)
}

var arguments = Array(CommandLine.arguments.dropFirst())[...]
var outPath: String?
var sourcePid: pid_t?
while let argument = arguments.popFirst(), argument != "--" {
    switch argument {
    case "--out": outPath = arguments.popFirst()
    case "--source-pid": sourcePid = arguments.popFirst().flatMap { pid_t($0) }
    default: fail("unknown argument \(argument)", status: 64)
    }
}
guard let outPath, let executable = arguments.first else {
    fail("usage: key-event-recorder --out FILE [--source-pid PID] -- COMMAND [ARGUMENT...]", status: 64)
}

struct Recorded { let type: CGEventType; let code: Int64; let flags: UInt64; let timestamp: UInt64; let autorepeat: Int64 }
nonisolated(unsafe) var recorded: [Recorded] = []
nonisolated(unsafe) var watchedPid: pid_t = sourcePid ?? -1
nonisolated(unsafe) var tapPort: CFMachPort?

let mask = (1 << CGEventType.keyDown.rawValue) | (1 << CGEventType.keyUp.rawValue)
    | (1 << CGEventType.flagsChanged.rawValue)
let callback: CGEventTapCallBack = { _, type, event, _ in
    // macOS turns a tap off when a callback is slow; turn it back on, or events would pass.
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        if let tapPort { CGEvent.tapEnable(tap: tapPort, enable: true) }
        return Unmanaged.passUnretained(event)
    }
    guard pid_t(event.getIntegerValueField(.eventSourceUnixProcessID)) == watchedPid else {
        return Unmanaged.passUnretained(event)
    }
    recorded.append(Recorded(
        type: type, code: event.getIntegerValueField(.keyboardEventKeycode), flags: event.flags.rawValue,
        timestamp: event.timestamp, autorepeat: event.getIntegerValueField(.keyboardEventAutorepeat)))
    return nil
}
guard let tap = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
                                  eventsOfInterest: CGEventMask(mask), callback: callback, userInfo: nil) else {
    fail("cannot create the event tap (Accessibility permission?): nothing run", status: 2)
}
tapPort = tap
CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, tap, 0), .commonModes)
CGEvent.tapEnable(tap: tap, enable: true)

let process = Process()
process.executableURL = URL(fileURLWithPath: executable)
process.arguments = Array(arguments.dropFirst())
process.terminationHandler = { _ in
    // Events posted right before the exit may still be on their way to the tap.
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { CFRunLoopStop(CFRunLoopGetMain()) }
}
do { try process.run() } catch { fail("cannot run \(executable): \(error)", status: 64) }
if sourcePid == nil { watchedPid = process.processIdentifier }
CFRunLoopRun()

var lines = ""
var previous: UInt64?
for event in recorded {
    let name = switch event.type {
    case .keyDown: "down"
    case .keyUp: "up"
    default: "flags"
    }
    let gap = previous.map { String(format: "%.3f", Double(Int64(event.timestamp) - Int64($0)) / 1_000_000) } ?? "-"
    lines += "\(name)\t\(event.code)\t0x\(String(event.flags, radix: 16))\t\(event.timestamp)\t\(gap)\t\(event.autorepeat)\n"
    previous = event.timestamp
}
do { try lines.write(toFile: outPath, atomically: true, encoding: .utf8) }
catch { fail("cannot write \(outPath): \(error)", status: 1) }
exit(process.terminationStatus)
