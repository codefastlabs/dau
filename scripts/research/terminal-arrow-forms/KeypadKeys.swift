import Darwin.ncurses

// Prints the codes ncurses gives for the keys typed, with keypad(TRUE), as a full-screen program
// reads them. Waits for the first key, then ends after a pause of 1.2 s.
let screen = initscr()
noecho()
keypad(screen, true)
var codes: [Int32] = []
while true {
    timeout(codes.isEmpty ? -1 : 1200)
    let code = getch()
    if code < 0 { break }
    codes.append(code)
}
endwin()
print("keys:", codes.map(String.init).joined(separator: " "))
