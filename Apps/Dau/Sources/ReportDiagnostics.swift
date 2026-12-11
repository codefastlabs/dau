import DauShared
import Foundation
import os

/// Dấu's own errors on this Mac that a report can carry ("Dấu’s Errors on This Mac" in
/// `ReportSheet`): the error and fault lines of its log and the input method's crashes, of
/// the last seven days. The sheet shows `logText` and `crashText` exactly as the issue gets
/// them (D8).
struct ReportDiagnostics: Equatable, Sendable {
    static let window: TimeInterval = 7 * 24 * 60 * 60
    /// The newest log lines the issue carries, so its URL stays short.
    static let sentLineLimit = 20

    /// Newest first.
    var faults: [FaultLogEntry] = []
    /// Newest first.
    var crashes: [InputMethodCrash] = []
    /// The host app's subsystem; the input method's sits under it (`FaultLogScan.isDau`).
    var subsystemPrefix = ""

    var isEmpty: Bool { faults.isEmpty && crashes.isEmpty }

    /// Reads the log and the crash reports; blocks, so callers stay off the main actor. A log
    /// store that cannot be opened (an account that is not an admin,
    /// docs/internal/research/DiagnosticLogging.md section 3) leaves `faults` empty.
    static func read(now: Date = Date(), reader: FaultLogReader? = .standard(),
                     crashDirectory: URL = InputMethodCrash.reportsDirectory) -> ReportDiagnostics {
        let since = now.addingTimeInterval(-window)
        var faults: [FaultLogEntry] = []
        if let reader {
            do {
                faults = try reader.faults(since: since)
            } catch {
                if logOnce.firstTime("report-fault-log-unreadable") {
                    Logger.app.error("event=report-fault-log-unreadable \(LoggedError.words(error), privacy: .public)")
                }
            }
        }
        return ReportDiagnostics(faults: faults, crashes: InputMethodCrash.recent(in: crashDirectory, since: since),
                                 subsystemPrefix: reader?.subsystemPrefix ?? "", since: since)
    }

    /// Keeps what happened since `since`, newest first.
    init(faults: [FaultLogEntry], crashes: [InputMethodCrash], subsystemPrefix: String, since: Date) {
        self.faults = faults.filter { $0.date >= since }.sorted { $0.date > $1.date }
        self.crashes = crashes.filter { $0.date >= since }.sorted { $0.date > $1.date }
        self.subsystemPrefix = subsystemPrefix
    }

    init() {}

    // MARK: Text

    /// "3 lines in the last 7 days".
    var logSummary: String {
        String(localized: "\(faults.count) lines in the last 7 days",
               comment: "Problem report sheet, under “Dấu’s Error Log”. %lld = error lines in Dấu’s log.")
    }

    /// The newest `sentLineLimit` lines, one per entry ("10/12 14:02  input method  event=…"),
    /// then "+N older lines" when there are more; nil without lines.
    func logText(timeZone: TimeZone = .current,
                 inputMethodLabel: String = String(localized: "input method",
                                                   comment: "Problem report sheet, Dấu’s error log: the line came from the input method.")) -> String? {
        guard !faults.isEmpty else { return nil }
        let appLabel = "Dấu"
        let width = max(appLabel.count, inputMethodLabel.count)
        let format = Self.dayAndTime(timeZone)
        var lines = faults.prefix(Self.sentLineLimit).map { entry in
            let source = entry.subsystem == subsystemPrefix ? appLabel : inputMethodLabel
            let message = entry.message.split(whereSeparator: \.isNewline).joined(separator: " ")
            return "\(format.string(from: entry.date))  \(source.padding(toLength: width, withPad: " ", startingAt: 0))  \(message)"
        }
        let older = faults.count - Self.sentLineLimit
        if older > 0 {
            lines.append(String(localized: "+\(older) older lines",
                                comment: "Problem report sheet, end of Dấu’s error log. %lld = lines left out."))
        }
        return lines.joined(separator: "\n")
    }

    /// "Once, on 10/12 at 14:02 · EXC_CRASH (SIGSEGV)", the newest crash; nil without one.
    func crashText(timeZone: TimeZone = .current) -> String? {
        guard let newest = crashes.first else { return nil }
        let day = Self.formatter("dd/MM", timeZone).string(from: newest.date)
        let time = Self.formatter("HH:mm", timeZone).string(from: newest.date)
        let when = String(localized: "\(day) at \(time)")
        let count = String(localized: "\(crashes.count) times, last on \(when)",
                           comment: "Problem report sheet, under “Input Method Quit Unexpectedly”. %lld = crashes in the last 7 days, %@ = date and time of the newest.")
        return [count, newest.exceptionName].compactMap { $0 }.joined(separator: " · ")
    }

    private static func dayAndTime(_ timeZone: TimeZone) -> DateFormatter {
        formatter("dd/MM HH:mm", timeZone)
    }

    private static func formatter(_ format: String, _ timeZone: TimeZone) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = timeZone
        formatter.dateFormat = format
        return formatter
    }
}
