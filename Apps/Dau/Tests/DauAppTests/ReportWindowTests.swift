import Foundation
import Testing
@testable import Dau

@Suite("Report log lines merged (D8)")
struct ReportLogLineTests {
    private let prefix = "com.example.dau"
    private let utc = TimeZone(identifier: "UTC")!
    private let now = Date(timeIntervalSince1970: 1_796_860_800) // 10/12 00:00 UTC

    private func fault(_ minutesAgo: Int, _ message: String, inputMethod: Bool = false) -> FaultLogEntry {
        FaultLogEntry(date: now.addingTimeInterval(-Double(minutesAgo) * 60), level: .error,
                      subsystem: inputMethod ? prefix + ".inputmethod.Dau" : prefix, category: "app", message: message)
    }

    private func diagnostics(_ faults: [FaultLogEntry]) -> ReportDiagnostics {
        ReportDiagnostics(faults: faults, crashes: [], subsystemPrefix: prefix,
                          since: now.addingTimeInterval(-ReportDiagnostics.window))
    }

    @Test("same source and message merge into one line with the newest time and ×N")
    func sameSourceAndMessageMerge() throws {
        let result = diagnostics([fault(30, "event=a"), fault(10, "event=a"), fault(20, "event=b"), fault(5, "event=a")])
        #expect(result.logLines.map(\.message) == ["event=a", "event=b"])
        #expect(result.logLines.map(\.count) == [3, 1])
        #expect(result.logLines.first?.newest == now.addingTimeInterval(-5 * 60))
        let text = try #require(result.logText(timeZone: utc, inputMethodLabel: "bộ gõ"))
        #expect(text == """
            09/12 23:55  Dấu    event=a  ×3
            09/12 23:40  Dấu    event=b
            """)
        #expect(result.logSummary == "4 lines in the last 7 days, merged into 2")
        #expect(diagnostics([fault(1, "event=a")]).logSummary == "1 lines in the last 7 days")
    }

    @Test("the same message from the app and from the input method stays two lines")
    func differentSourceDoesNotMerge() {
        let lines = diagnostics([fault(1, "event=x"), fault(2, "event=x", inputMethod: true)]).logLines
        #expect(lines.map(\.source) == [.app, .inputMethod])
        #expect(lines.map(\.count) == [1, 1])
    }

    @Test("the 20-line limit counts merged lines")
    func limitAfterMerging() throws {
        // 30 lines of 21 kinds: merged, one kind is left out.
        let faults = (1...21).map { fault($0, "event=\($0)") } + (1...9).map { fault(100 + $0, "event=1") }
        let result = diagnostics(faults)
        #expect(result.logLines.count == 21)
        let lines = try #require(result.logText(timeZone: utc)).components(separatedBy: "\n")
        #expect(lines.count == ReportDiagnostics.sentLineLimit + 1)
        #expect(lines.first?.hasSuffix("event=1  ×10") == true)
        #expect(lines.last == "+1 older lines")
        let twenty = (1...20).map { fault($0, "event=\($0)") } + (1...50).map { fault(100 + $0, "event=1") }
        #expect(try #require(diagnostics(twenty).logText(timeZone: utc)).components(separatedBy: "\n").count == 20)
    }

    @Test("the folder= value is stripped before lines show, merge and go out")
    func folderValueStripped() throws {
        #expect(ReportLogLine.withoutPrivateValues("event=cache-folder-unlisted folder=com.apple.Safari")
                == "event=cache-folder-unlisted folder=")
        #expect(ReportLogLine.withoutPrivateValues("folder=com.vng.zalo event=x") == "folder= event=x")
        #expect(ReportLogLine.withoutPrivateValues("event=x subfolder=keep") == "event=x subfolder=keep")
        let result = diagnostics([fault(1, "event=cache-folder-unlisted folder=com.apple.Safari"),
                                  fault(2, "event=cache-folder-unlisted folder=com.vng.zalo")])
        let text = try #require(result.logText(timeZone: utc))
        #expect(!text.contains("Safari") && !text.contains("zalo"))
        #expect(result.logLines.map(\.count) == [2])
    }

    @Test("without lines, the row's sentence is what the issue gets")
    func sentences() {
        let empty = diagnostics([])
        #expect(empty.logSentence == "Dấu found no errors in the last 7 days.")
        #expect(empty.logField(sendsLines: true) == empty.logSentence)
        #expect(empty.logField(sendsLines: false) == empty.logSentence)
        #expect(empty.crashField(sends: true) == "None in the last 7 days.")
        var unreadable = diagnostics([])
        unreadable.logState = .unreadable
        #expect(unreadable.logField(sendsLines: true) == "This account can’t read the macOS log, so the report goes without the log.")
        var timedOut = diagnostics([])
        timedOut.logState = .timedOut
        #expect(timedOut.logField(sendsLines: true)?.hasPrefix("Reading the log took too long") == true)
        let lines = diagnostics([fault(1, "event=a")])
        #expect(lines.logSentence == nil)
        #expect(lines.logField(sendsLines: false) == nil)
        #expect(lines.logField(sendsLines: true, timeZone: utc) == lines.logText(timeZone: utc))
        #expect(lines.logField(sendsLines: true, timeZone: utc)?.hasSuffix("event=a") == true)
    }

    @Test("a log read past its time limit stops as timed out, without waiting for the read")
    func readTimesOut() async {
        let clock = ContinuousClock()
        let start = clock.now
        let (faults, state) = await ReportDiagnostics.readLog(timeout: .milliseconds(50)) { _ in
            Thread.sleep(forTimeInterval: 2)
            return [FaultLogEntry(date: Date(), level: .error, subsystem: "s", category: "c", message: "m")]
        }
        #expect(state == .timedOut)
        #expect(faults.isEmpty)
        #expect(clock.now - start < .seconds(1))
    }

    @Test("a read that throws is unreadable; one that returns is read")
    func readResults() async {
        struct StoreClosed: Error {}
        let (_, unreadable) = await ReportDiagnostics.readLog(timeout: .seconds(5)) { _ in throw StoreClosed() }
        #expect(unreadable == .unreadable)
        let (faults, read) = await ReportDiagnostics.readLog(timeout: .seconds(5)) { _ in
            [FaultLogEntry(date: Date(), level: .error, subsystem: "s", category: "c", message: "m")]
        }
        #expect(read == .read)
        #expect(faults.count == 1)
    }

    @Test("a cancelled read returns at once")
    func readCancelled() async {
        let task = Task {
            await ReportDiagnostics.readLog(timeout: .seconds(30)) { shouldStop in
                while !shouldStop() { Thread.sleep(forTimeInterval: 0.01) }
                throw CancellationError()
            }
        }
        task.cancel()
        let (_, state) = await task.value
        #expect(state == .timedOut)
    }
}

@Suite("Report URL length and copy (D8)")
struct ReportURLTests {
    private func report(log: String?, keys: String = "tieengs Vieetj") -> ProblemReport {
        ProblemReport(app: "Google Chrome", website: "messenger.com", kind: .missingText, keys: keys,
                      got: "tiếng Vit", expected: "tiếng Việt", macOS: "macOS 27.2",
                      dauVersion: "Dấu 0.1.0 (6520, a1b2c3d)", typingMethod: "Telex", underline: "No Underline",
                      appVersion: "143.0", dauFaults: log, inputMethodCrashes: "1 times")
    }

    private func names(_ url: URL) -> [String] {
        (URLComponents(url: url, resolvingAgainstBaseURL: false)?.percentEncodedQuery ?? "")
            .split(separator: "&").map { String($0.split(separator: "=")[0]) }
    }

    @Test("the threshold sits below the 6,575 characters GitHub opened signed out")
    func threshold() {
        #expect(ProblemReport.maxURLLength < 6_575)
    }

    @Test("fits: the whole URL opens, the log in it")
    func underThreshold() {
        let short = report(log: "09/12 23:00  Dấu  event=x")
        guard case .open(let url) = short.openPlan() else { Issue.record("expected .open"); return }
        #expect(names(url).contains("dau-faults"))
        #expect(url == short.issueURL())
    }

    @Test("fits without the log: the URL has no log field and the log goes to the clipboard")
    func overThreshold() {
        let log = (1...20).map { "11/12 14:\($0)  Dấu  event=enable-failed kind=invalidSignature reason=\($0)  ×28" }
            .joined(separator: "\n")
        let long = report(log: String(repeating: log + "\n", count: 3))
        #expect(long.issueURL().absoluteString.count > ProblemReport.maxURLLength)
        guard case .copyLogThenOpen(let copied, let url) = long.openPlan() else { Issue.record("expected the clipboard"); return }
        #expect(copied == long.dauFaults)
        #expect(!names(url).contains("dau-faults"))
        #expect(names(url).contains("dau-crashes") && names(url).contains("keys"))
        #expect(url == long.issueURL(includingLog: false))
    }

    @Test("too long even without the log: the whole report goes to the clipboard and a blank issue opens")
    func tooLongEvenWithoutLog() {
        let longKeys = String(repeating: "tieengs Vieetj ", count: 500)
        for log in ["09/12 23:00  Dấu  event=x", nil] {
            let long = report(log: log, keys: longKeys)
            #expect(long.issueURL(includingLog: false).absoluteString.count > ProblemReport.maxURLLength)
            guard case .copyReportThenOpen(let text, let url) = long.openPlan() else {
                Issue.record("expected the whole report on the clipboard")
                continue
            }
            #expect(text == long.plainText)
            #expect(url == long.blankIssueURL())
        }
    }

    @Test("the blank issue: no template, the title and the paste prompt, encoded")
    func blankIssue() throws {
        let sample = report(log: nil)
        let url = sample.blankIssueURL()
        #expect(url.scheme == "https" && url.host == "github.com" && url.path == "/codefastlabs/dau/issues/new")
        #expect(names(url) == ["title", "body"])
        let raw = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false)?.percentEncodedQuery)
        #expect(!raw.contains(" ") && !raw.contains("+"))
        let values = Dictionary(uniqueKeysWithValues: raw.split(separator: "&").map { pair in
            let parts = pair.split(separator: "=", maxSplits: 1)
            return (String(parts[0]), String(parts[1]).removingPercentEncoding ?? "")
        })
        #expect(values["title"] == "Google Chrome: Missing Text")
        #expect(values["body"] == ProblemReport.pastePrompt)
        #expect(url.absoluteString.count < ProblemReport.maxURLLength)
    }

    @Test("the paste prompt and the too-long wording follow the artboard")
    func tooLongWording() {
        #expect(Catalog.text("Dấu copied this report to the clipboard because it is too long to prefill. Paste it here.", "vi")
                == "Dấu đã sao chép báo lỗi này vào bảng nhớ tạm vì nó dài quá để điền sẵn. Hãy dán vào đây.")
        #expect(Catalog.text("Copy Report and Open GitHub", "vi") == "Sao chép báo lỗi và mở GitHub")
        #expect(Catalog.text("This report is too long for GitHub to fill in, even without the log. When opening GitHub, Dấu copies the whole report to the clipboard, replacing what’s there, so you can paste it into the report page.", "vi")
                == "Báo lỗi này dài quá để GitHub điền sẵn, kể cả khi bỏ nhật ký. Khi mở GitHub, Dấu sao chép cả báo lỗi vào bảng nhớ tạm, thay cho thứ đang có trong đó, để bạn dán vào trang báo lỗi.")
    }

    @Test("Copy Report holds every field the issue gets")
    func plainText() {
        let text = report(log: "09/12 23:00  Dấu  event=x").plainText
        for part in ["Google Chrome: Missing Text", "Google Chrome 143.0", "messenger.com", "tieengs Vieetj",
                     "tiếng Vit", "tiếng Việt", "macOS 27.2", "Telex", "09/12 23:00  Dấu  event=x", "1 times"] {
            #expect(text.contains(part), "\(part)")
        }
    }
}

@Suite("Report window close rule (HIG Modality)")
struct ReportCloseRuleTests {
    @Test("an empty draft closes at once")
    func emptyCloses() {
        var state = ReportDraftState()
        #expect(state.closeDecision == .close)
        // Not typed text: the app, the kind and the checkboxes.
        state.fields.appID = "com.google.Chrome"
        state.fields.kind = .wrongMarks
        state.fields.sendsFaults = false
        state.fields.website = "   "
        #expect(state.closeDecision == .close)
    }

    @Test("typed text asks before closing")
    func typedTextAsks() {
        for path in [\ReportFields.website, \.keys, \.got, \.expected] {
            var state = ReportDraftState()
            state.fields[keyPath: path] = "x"
            #expect(state.closeDecision == .askToDiscard)
        }
    }

    @Test("after opening GitHub the window closes without asking, until the next edit")
    func openedThenEdited() {
        var state = ReportDraftState()
        state.fields.keys = "tieengs"
        state.markOpenedOnGitHub()
        #expect(state.isOpenedOnGitHub)
        #expect(state.closeDecision == .close)
        // Setting a field to the value it has is no edit.
        state.fields.keys = "tieengs"
        #expect(state.closeDecision == .close)
        state.fields.keys = "tieengs Vieetj"
        #expect(!state.isOpenedOnGitHub)
        #expect(state.closeDecision == .askToDiscard)
        state.markOpenedOnGitHub()
        state.fields.kind = .other
        #expect(!state.isOpenedOnGitHub)
        #expect(state.closeDecision == .askToDiscard)
    }
}
