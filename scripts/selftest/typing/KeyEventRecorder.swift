// Records keyboard events as the apps would receive them, with an active event tap at the session
// level. Used to check what key-sender (or System Events) really posts, and to compare it with a
// real keyboard: order, type, key code, flags, time stamp and source of every event.
//
// Usage: key-event-recorder --out FILE [--source-pid PID] -- COMMAND [ARGUMENT...]
//        key-event-recorder --out FILE --listen SECONDS
//   With COMMAND: runs it and records the key events posted by it, or by PID when given (System
//   Events posts the keys of `osascript … keystroke`, not osascript itself), and drops them so no
//   app gets them. Stops when COMMAND exits.
//   With --listen: records the key events of every source for SECONDS and lets them through, so
//   a person can type into an app while it records.
//   FILE: one line per event, tab-separated: type (down, up, flags), key code, flags in hex,
//   time stamp in ns, gap since the event before in ms, autorepeat, source PID, source state ID
//   (1 HID system state, 0 combined session state, -1 private), keyboard type, the
//   device-independent flags (mask 0xffff0000) in hex and the device-dependent ones (0xffff) in
//   hex.
// Exit: COMMAND's status (0 with --listen); 2 the tap could not be created (no Accessibility
// permission): nothing was run, so no key could reach an app.
import CoreGraphics
import Foundation

func fail(_ message: String, status: Int32) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(status)
}

var arguments = Array(CommandLine.arguments.dropFirst())[...]
var outPath: String?
var sourcePid: pid_t?
var listenSeconds: Double?
while let argument = arguments.popFirst(), argument != "--" {
    switch argument {
    case "--out": outPath = arguments.popFirst()
    case "--source-pid": sourcePid = arguments.popFirst().flatMap { pid_t($0) }
    case "--listen": listenSeconds = arguments.popFirst().flatMap { Double($0) }
    default: fail("unknown argument \(argument)", status: 64)
    }
}
let usage =
    "usage: key-event-recorder --out FILE [--source-pid PID] -- COMMAND [ARGUMENT...] | --out FILE --listen SECONDS"
guard let outPath, (listenSeconds == nil) != (arguments.first == nil) else {
    fail(usage, status: 64)
}
if let listenSeconds, listenSeconds <= 0 || sourcePid != nil { fail(usage, status: 64) }
let listening = listenSeconds != nil

struct Recorded {
    let type: CGEventType, code: Int64, flags: UInt64, timestamp: UInt64, autorepeat: Int64
    let sourcePid: Int64, sourceStateID: Int64, keyboardType: Int64
}
nonisolated(unsafe) var recorded: [Recorded] = []
nonisolated(unsafe) var watchedPid: pid_t = sourcePid ?? -1
nonisolated(unsafe) var tapPort: CFMachPort?

let mask =
    (1 << CGEventType.keyDown.rawValue) | (1 << CGEventType.keyUp.rawValue)
    | (1 << CGEventType.flagsChanged.rawValue)
let callback: CGEventTapCallBack = { _, type, event, _ in
    // macOS turns a tap off when a callback is slow; turn it back on, or events would pass.
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        if let tapPort { CGEvent.tapEnable(tap: tapPort, enable: true) }
        return Unmanaged.passUnretained(event)
    }
    let pid = event.getIntegerValueField(.eventSourceUnixProcessID)
    guard listening || pid_t(pid) == watchedPid else { return Unmanaged.passUnretained(event) }
    recorded.append(
        Recorded(
            type: type, code: event.getIntegerValueField(.keyboardEventKeycode),
            flags: event.flags.rawValue,
            timestamp: event.timestamp,
            autorepeat: event.getIntegerValueField(.keyboardEventAutorepeat),
            sourcePid: pid, sourceStateID: event.getIntegerValueField(.eventSourceStateID),
            keyboardType: event.getIntegerValueField(.keyboardEventKeyboardType)))
    return listening ? Unmanaged.passUnretained(event) : nil
}
guard
    let tap = CGEvent.tapCreate(
        tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
        eventsOfInterest: CGEventMask(mask), callback: callback, userInfo: nil)
else {
    fail("cannot create the event tap (Accessibility permission?): nothing run", status: 2)
}
tapPort = tap
CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, tap, 0), .commonModes)
CGEvent.tapEnable(tap: tap, enable: true)

var status: Int32 = 0
if let listenSeconds {
    FileHandle.standardError.write(
        Data("recording every key event for \(Int(listenSeconds)) s\n".utf8))
    DispatchQueue.main.asyncAfter(deadline: .now() + listenSeconds) {
        CFRunLoopStop(CFRunLoopGetMain())
    }
    CFRunLoopRun()
} else {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: arguments.first!)
    process.arguments = Array(arguments.dropFirst())
    process.terminationHandler = { _ in
        // Events posted right before the exit may still be on their way to the tap.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { CFRunLoopStop(CFRunLoopGetMain()) }
    }
    do { try process.run() } catch { fail("cannot run \(arguments.first!): \(error)", status: 64) }
    if sourcePid == nil { watchedPid = process.processIdentifier }
    CFRunLoopRun()
    status = process.terminationStatus
}

var lines = ""
var previous: UInt64?
for event in recorded {
    let name =
        switch event.type {
        case .keyDown: "down"
        case .keyUp: "up"
        default: "flags"
        }
    let gap =
        previous.map {
            String(format: "%.3f", Double(Int64(event.timestamp) - Int64($0)) / 1_000_000)
        } ?? "-"
    let hex = { (value: UInt64) in "0x" + String(value, radix: 16) }
    lines +=
        [
            name, "\(event.code)", hex(event.flags), "\(event.timestamp)", gap,
            "\(event.autorepeat)",
            "\(event.sourcePid)", "\(event.sourceStateID)", "\(event.keyboardType)",
            hex(event.flags & 0xffff_0000), hex(event.flags & 0xffff),
        ].joined(separator: "\t") + "\n"
    previous = event.timestamp
}
do { try lines.write(toFile: outPath, atomically: true, encoding: .utf8) } catch {
    fail("cannot write \(outPath): \(error)", status: 1)
}
exit(status)
