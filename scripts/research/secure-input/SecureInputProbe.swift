// Tool of scripts/research/secure-input/probe.sh, which checks the call and documents the modes:
// list, current, secure-state ("on" or "off"), register PATH (prints the status), and
// hold SECONDS (prints "held", then "released timeout" or "released signal").
import Carbon
import Foundation

func sourceID(_ source: TISInputSource) -> String {
    guard let raw = TISGetInputSourceProperty(source, kTISPropertyInputSourceID) else { return "?" }
    return Unmanaged<CFString>.fromOpaque(raw).takeUnretainedValue() as String
}

/// `TISCreateSecureKeyboardInputSourceList` is exported by HIToolbox (HIToolbox.tbd of the SDK)
/// but has no header; the two-argument shape of `TISCreateInputSourceList` is assumed, and the
/// result does not depend on the second argument (macOS 27.2).
func secureCandidates() -> [String]? {
    typealias Create = @convention(c) (CFDictionary?, Bool) -> Unmanaged<CFArray>?
    guard let symbol = dlsym(dlopen(nil, RTLD_NOW), "TISCreateSecureKeyboardInputSourceList") else {
        return nil
    }
    let create = unsafeBitCast(symbol, to: Create.self)
    guard let list = create(nil, false)?.takeRetainedValue() as? [TISInputSource] else {
        return nil
    }
    return list.map(sourceID)
}

/// Lines go out at once: the caller reads "held" while this process keeps running.
func emit(_ line: String) {
    print(line)
    fflush(stdout)
}

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(1)
}

/// Holds secure input until the time is up or a stop signal comes; the system also lets go
/// when the process ends some other way.
func hold(seconds: Double) -> Never {
    EnableSecureEventInput()
    guard IsSecureEventInputEnabled() else { fail("EnableSecureEventInput did not take") }
    emit("held")
    let stops = [SIGTERM, SIGINT, SIGHUP].map { number -> DispatchSourceSignal in
        signal(number, SIG_IGN)
        let source = DispatchSource.makeSignalSource(signal: number, queue: .main)
        source.setEventHandler { release(reason: "signal") }
        source.resume()
        return source
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds) { release(reason: "timeout") }
    withExtendedLifetime(stops) { dispatchMain() }
}

func release(reason: String) -> Never {
    DisableSecureEventInput()
    emit("released \(reason)")
    exit(0)
}

let arguments = Array(CommandLine.arguments.dropFirst())
switch (arguments.first, arguments.count) {
case ("list", 1):
    guard let ids = secureCandidates() else {
        fail("TISCreateSecureKeyboardInputSourceList is missing")
    }
    for id in ids { print(id) }
case ("current", 1):
    print(sourceID(TISCopyCurrentKeyboardInputSource().takeRetainedValue()))
case ("secure-state", 1):
    print(IsSecureEventInputEnabled() ? "on" : "off")
case ("hold", 2):
    guard let seconds = Double(arguments[1]), seconds > 0 else { exit(2) }
    hold(seconds: seconds)
case ("register", 2):
    let status = TISRegisterInputSource(URL(fileURLWithPath: arguments[1]) as CFURL)
    print(status)
    exit(status == noErr ? 0 : 1)
default:
    exit(2)
}
