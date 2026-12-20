// Prints the window number of the frontmost app's front ordinary (layer 0) on-screen window, the
// number `screencapture -l` takes to picture that window alone. Exits 1 when there is none.
//
// Usage: front-window
import AppKit

// NSWorkspace updates frontmostApplication from notifications delivered on the run loop, which a
// command-line tool never runs on its own.
RunLoop.current.run(mode: .default, before: Date())
guard let pid = NSWorkspace.shared.frontmostApplication?.processIdentifier else { exit(1) }

let windows =
    CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
    as? [[String: Any]] ?? []
let front = windows.first {
    ($0[kCGWindowOwnerPID as String] as? Int).map(pid_t.init) == pid
        && ($0[kCGWindowLayer as String] as? Int) == 0
}
guard let number = front?[kCGWindowNumber as String] as? Int else { exit(1) }
print(number)
