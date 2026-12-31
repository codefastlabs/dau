// Says in a few lines what went wrong in one cell of typing/run.sh, so the cell's whole log (about
// 70 KB) is read only when these lines do not settle it. Joins the keys the key sender posted
// (KeySender.swift --log) with the input method's `key` and `replace` lines, by time and order. Checked by scripts/tests/cell-digest-tests.sh.
//
// Usage: cell-digest foreign --posted FILE --log FILE
//        cell-digest digest --posted FILE --log FILE --expect TEXT --got TEXT
//   --posted  one line per key posted: uptime ns, a TAB, the key as KeySender.swift labels it
//   --log     the cell's lines, cut by CellLog.swift
//
// foreign  prints how many keys the input method handled that the script did not post: someone typed
//          during the cell. Prints "-" when that cannot be told: no log, no posted keys, or more
//          keys without a match than with one.
// digest   prints where the text parts from the expected one, the words that differ, and the keys
//          around that place: pause before it, what the input method did (deleted, inserted, the
//          range replaced) and the log fields that are not at their usual value, under their names
//          in DiagnosticFormat.swift. The text of a foreign key is not in the log (D8).
// Exit status: 0; 2 wrong arguments.
import Foundation

struct LoggedKey {
    let time: Int
    let seq: String
    let kind: String
    let line: Substring
}

struct Row {
    let time: Int
    let label: String
    let logged: LoggedKey?
    let isForeign: Bool
}

/// macOS stamps a posted event anew on its way: the input method saw it 3 to 34 ms after the post
/// (TextEdit, Safari, Chrome on macOS 27.3.1). So keys are paired in order, each posted key with the
/// first free one that follows it within `reach`.
let slack = 1_000_000
let reach = 250_000_000

func field(_ line: Substring, _ name: String) -> String? {
    guard let start = line.range(of: " \(name)=") else { return nil }
    return String(line[start.upperBound...].prefix { $0 != " " })
}

func value(_ name: String) -> String? {
    let arguments = CommandLine.arguments
    guard let index = arguments.firstIndex(of: name), index + 1 < arguments.count else {
        return nil
    }
    return arguments[index + 1]
}

func lines(_ option: String) -> [Substring] {
    guard let path = value(option), let text = try? String(contentsOfFile: path, encoding: .utf8)
    else { return [] }
    return text.split(separator: "\n")
}

func usage() -> Never {
    FileHandle.standardError.write(
        Data(
            "usage: cell-digest foreign|digest --posted FILE --log FILE [--expect TEXT --got TEXT]\n"
                .utf8))
    exit(2)
}

let posted: [(time: Int, label: String)] = lines("--posted").compactMap { line in
    let columns = line.split(separator: "\t", maxSplits: 1)
    guard columns.count == 2, let time = Int(columns[0]) else { return nil }
    return (time, String(columns[1]))
}
let log = lines("--log")
let keys: [LoggedKey] = log.compactMap { line in
    guard line.contains("] key kind="), let time = field(line, "ev_ns").flatMap(Int.init), time > 0
    else { return nil }
    return LoggedKey(
        time: time, seq: field(line, "seq") ?? "", kind: field(line, "kind") ?? "?", line: line)
}
var replaces: [String: Substring] = [:]
for line in log where line.contains("] replace kind=") {
    if let seq = field(line, "seq") { replaces[seq] = line }
}

/// Every posted key with its log line, and the foreign keys between them, in time order.
func joinedRows() -> [Row] {
    // An app that hands the same event over twice gives two lines with one stamp.
    var stamps = Set<Int>()
    let free = keys.filter { stamps.insert($0.time).inserted }.sorted { $0.time < $1.time }
    var rows: [Row] = []
    var next = 0
    func addForeign(before time: Int) {
        while next < free.count, free[next].time < time {
            rows.append(
                Row(time: free[next].time, label: "‹lạ›", logged: free[next], isForeign: true))
            next += 1
        }
    }
    for key in posted {
        addForeign(before: key.time - slack)
        var logged: LoggedKey?
        if next < free.count, free[next].time <= key.time + reach {
            logged = free[next]
            next += 1
        }
        rows.append(Row(time: key.time, label: key.label, logged: logged, isForeign: false))
    }
    addForeign(before: .max)
    return rows.sorted { $0.time < $1.time }
}

let rows = joinedRows()
let foreignCount = rows.count { $0.isForeign }
let matchedCount = rows.count { !$0.isForeign && $0.logged != nil }
let foreignIsKnown = matchedCount > 0 && foreignCount <= matchedCount

/// The logged fields that are not at their usual value.
func unusual(_ key: LoggedKey, _ replace: Substring?) -> [String] {
    var parts: [String] = []
    func note(_ line: Substring, _ name: String, usual: Set<String>) {
        if let text = field(line, name), !usual.contains(text) { parts.append("\(name)=\(text)") }
    }
    note(key.line, "typed_read", usual: ["none"])
    note(key.line, "diff", usual: ["-", "0"])
    note(key.line, "held", usual: ["0"])
    note(key.line, "mid_replace", usual: ["0"])
    if let handled = field(key.line, "t_ns").flatMap(Int.init), handled - key.time > 20_000_000 {
        parts.append("tới muộn \((handled - key.time) / 1_000_000) ms")
    }
    if let replace {
        note(replace, "reject", usual: ["-"])
        note(replace, "replayed", usual: ["-1"])
        if let expected = field(replace, "expected"), expected != "-1",
            let caret = field(replace, "sel")?.split(separator: ",").first, expected != caret
        {
            parts.append("con trỏ ở \(caret), Dấu chờ \(expected)")
        }
    }
    return parts
}

func describe(_ row: Row, after previous: Row?) -> String {
    var text = "  \(row.label == " " ? "␣" : row.label)"
    if let previous { text += "  +\((row.time - previous.time) / 1_000_000) ms" }
    guard let key = row.logged else { return text + "  không tới bộ gõ" }
    text += "  \(key.kind)"
    let replace = replaces[key.seq]
    if let replace {
        text +=
            " xoá \(field(replace, "del") ?? "?") chèn \(field(replace, "ins_len") ?? "?")"
            + " ở \(field(replace, "rep") ?? "?")"
    }
    let notes = unusual(key, replace)
    return notes.isEmpty ? text : text + "  [" + notes.joined(separator: ", ") + "]"
}

func excerpt(_ text: [Character], at offset: Int) -> String {
    let start = max(0, offset - 12)
    let end = min(text.count, offset + 20)
    let body = String(text[start..<end]).replacingOccurrences(of: "\n", with: "⏎")
    return (start > 0 ? "…" : "") + body + (end < text.count ? "…" : "")
}

/// The row the text went wrong at: the first replacement that reaches past `offset`, else the first
/// key of the word `offset` is in.
func anchor(offset: Int, expected: [Character]) -> Int? {
    let byRange = rows.firstIndex { row in
        guard let seq = row.logged?.seq, let line = replaces[seq],
            let location = field(line, "rep")?.split(separator: ",").first.flatMap({ Int($0) }),
            let inserted = field(line, "ins_len").flatMap(Int.init)
        else { return false }
        return location + inserted > offset
    }
    if let byRange { return byRange }
    var breaks = expected.prefix(offset).count { $0.isWhitespace }
    for index in rows.indices {
        if breaks == 0 { return index }
        if [" ", "↩", "⇥", "{return}", "{tab}", "{space}"].contains(rows[index].label) {
            breaks -= 1
        }
    }
    return rows.isEmpty ? nil : rows.count - 1
}

switch CommandLine.arguments.dropFirst().first {
case "foreign":
    print(foreignIsKnown ? String(foreignCount) : "-")
case "digest":
    guard let expectText = value("--expect"), let gotText = value("--got") else { usage() }
    let expected = Array(expectText)
    let got = Array(gotText)
    let offset = zip(expected, got).prefix { $0 == $1 }.count
    print("lệch từ ký tự \(offset + 1) (mong đợi \(expected.count) ký tự, đọc lại \(got.count))")
    print("  mong đợi: \"\(excerpt(expected, at: offset))\"")
    print("  đọc lại:  \"\(excerpt(got, at: offset))\"")
    let wanted = expectText.split(whereSeparator: \.isWhitespace)
    let read = gotText.split(whereSeparator: \.isWhitespace)
    if wanted.count == read.count {
        let wrong = zip(wanted, read).filter { $0 != $1 }
        let shown = wrong.prefix(4).map { "\($0) → \($1)" }.joined(separator: ", ")
        print("từ sai: \(wrong.count)/\(wanted.count): \(shown)\(wrong.count > 4 ? ", …" : "")")
    } else {
        print("số từ khác: mong đợi \(wanted.count), đọc lại \(read.count)")
    }
    if foreignIsKnown, foreignCount > 0 {
        print("phím lạ: \(foreignCount) (bộ gõ nhận, script không gửi)")
    }
    // An app takes some shortcuts ({cmd+l}) before the input method sees them: not a loss.
    let lost = rows.count { !$0.isForeign && $0.logged == nil && !$0.label.hasPrefix("{") }
    if !keys.isEmpty, lost > 0 { print("phím không tới bộ gõ: \(lost)/\(posted.count)") }
    if keys.isEmpty {
        print("không có nhật ký phím của bộ gõ cho ô này")
    } else if let center = anchor(offset: offset, expected: expected) {
        print("phím quanh chỗ lệch:")
        for index in max(0, center - 4)...min(rows.count - 1, center + 3) {
            print(describe(rows[index], after: index > 0 ? rows[index - 1] : nil))
        }
    }
default:
    usage()
}
