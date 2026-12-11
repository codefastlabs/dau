import Foundation
import Testing
@testable import Dau

@Suite("Input method crash reports (D8)")
struct InputMethodCrashTests {
    private let modified = Date(timeIntervalSince1970: 1_000)

    private func ips(_ header: String, _ body: String? = nil) -> Data {
        Data((body.map { header + "\n" + $0 } ?? header).utf8)
    }

    @Test func headerTimeAndExceptionAreRead() throws {
        let data = ips(#"{"app_name":"DauInputMethod","timestamp":"2026-12-10 14:02:33.00 +0700","app_version":"0.1.0","build_version":"6520","bug_type":"309"}"#,
                       #"{"procName":"DauInputMethod","exception":{"codes":"0x0","type":"EXC_CRASH","signal":"SIGSEGV"},"threads":[]}"#)
        let crash = try #require(InputMethodCrash(ips: data, modified: modified))
        #expect(crash.date == Date(timeIntervalSince1970: 1_796_886_153))
        #expect(crash.exceptionName == "EXC_CRASH (SIGSEGV)")
    }

    @Test func missingFieldsLeaveTheirPartOut() throws {
        let noTime = try #require(InputMethodCrash(ips: ips(#"{"app_name":"DauInputMethod"}"#,
                                                                #"{"exception":{"type":"EXC_GUARD"}}"#), modified: modified))
        #expect(noTime.date == modified)
        #expect(noTime.exceptionName == "EXC_GUARD")
        let headerOnly = try #require(InputMethodCrash(ips: ips(#"{"timestamp":"garbled"}"#), modified: modified))
        #expect(headerOnly.date == modified)
        #expect(headerOnly.exceptionName == nil)
        let badBody = try #require(InputMethodCrash(ips: ips("{}", "not json"), modified: modified))
        #expect(badBody.exceptionName == nil)
    }

    @Test func garbageIsNoCrash() {
        #expect(InputMethodCrash(ips: Data(), modified: modified) == nil)
        #expect(InputMethodCrash(ips: ips("not json", "{}"), modified: modified) == nil)
        #expect(InputMethodCrash(ips: ips("[1,2]"), modified: modified) == nil)
    }

    @Test func onlyTheInputMethodsReportsCount() {
        #expect(InputMethodCrash.isReportName("DauInputMethod-2026-12-10-140233.ips"))
        #expect(!InputMethodCrash.isReportName("Dau-2026-12-10-140233.ips"))
        #expect(!InputMethodCrash.isReportName("DauInputMethod-2026-12-10-140233.diag"))
        #expect(!InputMethodCrash.isReportName("ExcUserFault_DauInputMethod-2026-12-10.ips"))
    }

    @Test func recentReadsOnlyReportsModifiedInTheWindow() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("InputMethodCrashTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let now = Date()
        func write(_ name: String, daysAgo: Double) throws {
            let file = directory.appendingPathComponent(name)
            try ips("{}", #"{"exception":{"type":"EXC_CRASH","signal":"SIGABRT"}}"#).write(to: file)
            try FileManager.default.setAttributes([.modificationDate: now.addingTimeInterval(-daysAgo * 86_400)],
                                                  ofItemAtPath: file.path)
        }
        try write("DauInputMethod-new.ips", daysAgo: 1)
        try write("DauInputMethod-old.ips", daysAgo: 8)
        try write("Other-new.ips", daysAgo: 1)
        let crashes = InputMethodCrash.recent(in: directory, since: now.addingTimeInterval(-ReportDiagnostics.window))
        #expect(crashes.count == 1)
        #expect(InputMethodCrash.recent(in: directory.appendingPathComponent("missing"), since: .distantPast).isEmpty)
    }
}

@Suite("Dấu's errors in a report (D8)")
struct ReportDiagnosticsTests {
    private let prefix = "com.example.dau"
    private let utc = TimeZone(identifier: "UTC")!
    private let now = Date(timeIntervalSince1970: 1_796_860_800) // 10/12 00:00 UTC

    private func fault(_ minutesAgo: Int, _ subsystem: String? = nil, _ message: String = "event=x") -> FaultLogEntry {
        FaultLogEntry(date: now.addingTimeInterval(-Double(minutesAgo) * 60), level: .error,
                      subsystem: subsystem ?? prefix, category: "app", message: message)
    }

    private func diagnostics(faults: [FaultLogEntry] = [], crashes: [InputMethodCrash] = []) -> ReportDiagnostics {
        ReportDiagnostics(faults: faults, crashes: crashes, subsystemPrefix: prefix,
                          since: now.addingTimeInterval(-ReportDiagnostics.window))
    }

    @Test func onlyTheLastSevenDaysNewestFirst() {
        let week = 7 * 24 * 60
        let result = diagnostics(faults: [fault(10, nil, "event=a"), fault(week + 1, nil, "event=old"), fault(5, nil, "event=b")],
                                 crashes: [InputMethodCrash(date: now.addingTimeInterval(-Double(week + 1) * 60), exceptionType: "EXC_CRASH", signal: nil)])
        #expect(result.faults.map(\.message) == ["event=b", "event=a"])
        #expect(result.crashes.isEmpty)
    }

    @Test func logLinesNameTheSourceAndKeepOneLineEach() throws {
        let result = diagnostics(faults: [fault(60, prefix + ".inputmethod.Dau", "event=menu-nil\nmain=0"),
                                          fault(120, prefix, "event=install-copy-failed code=513")])
        let text = try #require(result.logText(timeZone: utc, inputMethodLabel: "bộ gõ"))
        #expect(text == """
            09/12 23:00  bộ gõ  event=menu-nil main=0
            09/12 22:00  Dấu    event=install-copy-failed code=513
            """)
    }

    @Test func logIsCappedWithTheOlderCount() throws {
        let result = diagnostics(faults: (1...23).map { fault($0, nil, "event=\($0)") })
        let lines = try #require(result.logText(timeZone: utc)).components(separatedBy: "\n")
        #expect(lines.count == ReportDiagnostics.sentLineLimit + 1)
        #expect(lines.first?.hasSuffix("event=1") == true)
        #expect(lines[ReportDiagnostics.sentLineLimit - 1].hasSuffix("event=20"))
        #expect(lines.last == "+3 older lines")
        let exact = try #require(diagnostics(faults: (1...20).map { fault($0) }).logText(timeZone: utc))
        #expect(!exact.contains("older"))
    }

    @Test func crashTextNamesTheNewest() throws {
        let crashes = [InputMethodCrash(date: now.addingTimeInterval(-3_600), exceptionType: "EXC_BAD_ACCESS", signal: "SIGBUS"),
                       InputMethodCrash(date: now.addingTimeInterval(-60), exceptionType: "EXC_CRASH", signal: "SIGSEGV")]
        let text = try #require(diagnostics(crashes: crashes).crashText(timeZone: utc))
        #expect(text == "2 times, last on 09/12 at 23:59 · EXC_CRASH (SIGSEGV)")
        let one = try #require(diagnostics(crashes: [crashes[1]]).crashText(timeZone: utc))
        #expect(one == "Once, on 09/12 at 23:59 · EXC_CRASH (SIGSEGV)")
        #expect(diagnostics().crashText() == nil)
        #expect(diagnostics().logText() == nil)
    }

    @Test func aFieldIsSentOnlyWhenItsCheckboxIsOn() {
        let base = ProblemReport(app: "Notes", macOS: "macOS 27.2", dauVersion: "Dấu 0.1.0", typingMethod: "Telex",
                                 underline: "No Underline")
        #expect(!base.fields.map(\.id).contains("dau-faults"))
        #expect(!base.fields.map(\.id).contains("dau-crashes"))
        var on = base
        on.dauFaults = "09/12 23:00  Dấu  event=x"
        on.inputMethodCrashes = "2 times"
        let values = Dictionary(uniqueKeysWithValues: on.fields.map { ($0.id, $0.value) })
        #expect(values["dau-faults"] == on.dauFaults)
        #expect(values["dau-crashes"] == "2 times")
    }

    @Test func vietnameseWordingFollowsTheArtboard() {
        #expect(Catalog.text("Dấu’s Errors on This Mac", "vi") == "Lỗi của Dấu trên máy này")
        #expect(Catalog.text("Dấu’s Error Log", "vi") == "Nhật ký lỗi của Dấu")
        #expect(Catalog.text("Input Method Quit Unexpectedly", "vi") == "Bộ gõ thoát đột ngột")
        #expect(Catalog.text("%lld lines in the last 7 days", "vi") == "%lld dòng trong 7 ngày qua")
        #expect(Catalog.text("%lld times, last on %@", "vi") == "%lld lần, gần nhất %@")
        #expect(Catalog.text("Once, on %@", "vi") == "1 lần, %@")
        #expect(Catalog.text("+%lld older lines", "vi") == "+%lld dòng cũ hơn")
        #expect(Catalog.text("input method", "vi") == "bộ gõ")
        #expect(Catalog.text("%lld lines in the last 7 days, merged into %lld", "vi") == "%1$lld dòng trong 7 ngày qua, gộp còn %2$lld dòng")
        #expect(Catalog.text("Reading Dấu’s error log and crash reports…", "vi") == "Đang đọc nhật ký lỗi và báo cáo crash của Dấu…")
        #expect(Catalog.text("Dấu found no errors in the last 7 days.", "vi") == "Không thấy lỗi nào của Dấu trong 7 ngày qua.")
        #expect(Catalog.text("None in the last 7 days.", "vi") == "Không có lần nào trong 7 ngày qua.")
        #expect(Catalog.text("This account can’t read the macOS log, so the report goes without the log.", "vi")
                == "Tài khoản này không đọc được nhật ký của macOS, nên báo lỗi gửi đi không kèm nhật ký.")
        #expect(Catalog.text("Reading the log took too long, so Dấu stopped. The report goes without the log unless you read it again.", "vi")
                == "Đọc nhật ký lâu quá nên Dấu đã dừng. Báo lỗi gửi đi không kèm nhật ký, trừ khi bạn đọc lại.")
        #expect(Catalog.text("Read Again", "vi") == "Đọc lại")
    }
}
