// Moves the pointer to a point and optionally clicks or double-clicks there: synthetic CGEvents
// posted at kCGHIDEventTap, each stamped with the time it was posted, the button held
// briefly, the second click of a double-click numbered 2 as macOS numbers a real one.
//
// Usage: pointer move X Y | pointer click X Y | pointer doubleclick X Y
//   (global points, origin top left of the main display)
//
// Some apps show a control only while the pointer hovers over its bar (Notion's page "•••"),
// and a click posted where the pointer has not moved to lands before the control is drawn. This
// tool posts a real move, waits for the app to draw the hovered bar, then clicks.
import CoreGraphics
import Foundation

let arguments = CommandLine.arguments
guard arguments.count == 4, ["move", "click", "doubleclick"].contains(arguments[1]),
    let x = Double(arguments[2]), let y = Double(arguments[3])
else {
    FileHandle.standardError.write(Data("usage: pointer move|click|doubleclick X Y\n".utf8))
    exit(2)
}
let point = CGPoint(x: x, y: y)
let source = CGEventSource(stateID: .hidSystemState)

func post(_ type: CGEventType, at location: CGPoint = point, clickState: Int64 = 1) {
    guard
        let event = CGEvent(
            mouseEventSource: source, mouseType: type, mouseCursorPosition: location,
            mouseButton: .left)
    else { return }
    if type != .mouseMoved { event.setIntegerValueField(.mouseEventClickState, value: clickState) }
    event.timestamp = clock_gettime_nsec_np(CLOCK_UPTIME_RAW)
    event.post(tap: .cghidEventTap)
}

func click(_ clickState: Int64) {
    post(.leftMouseDown, clickState: clickState)
    usleep(60_000)
    post(.leftMouseUp, clickState: clickState)
}

// The pointer comes from a little way off, so the app sees it move onto the point even when an
// earlier click left it resting there: Notion draws its page bar after such a move.
post(.mouseMoved, at: CGPoint(x: point.x - 40, y: point.y + 20))
usleep(80_000)
post(.mouseMoved)
usleep(400_000)  // the hovered bar fades in before it takes clicks
switch arguments[1] {
case "click":
    click(1)
case "doubleclick":
    click(1)
    usleep(120_000)  // well inside the system's double-click interval
    click(2)
default:
    break
}
