import Foundation
import Testing

@testable import Dau

@Suite("Fault log reader filter (D8)")
struct FaultLogReaderTests {
    private let prefix = "com.example.dau"

    private func entry(
        _ subsystem: String, _ level: FaultLogEntry.Level, _ message: String = "event=x"
    ) -> FaultLogEntry {
        FaultLogEntry(
            date: Date(timeIntervalSince1970: 0), level: level, subsystem: subsystem,
            category: "install", message: message)
    }

    @Test func subsystemsOfTheAppAndItsInputMethodAreDau() {
        #expect(FaultLogScan.isDau(subsystem: prefix, prefix: prefix))
        #expect(FaultLogScan.isDau(subsystem: prefix + ".inputmethod.Dau", prefix: prefix))
        #expect(!FaultLogScan.isDau(subsystem: prefix + "x", prefix: prefix))
        #expect(!FaultLogScan.isDau(subsystem: "com.example", prefix: prefix))
        #expect(!FaultLogScan.isDau(subsystem: "com.apple.TextInput", prefix: prefix))
        #expect(!FaultLogScan.isDau(subsystem: "anything", prefix: ""))
    }

    @Test func onlyErrorAndFaultAreFaults() {
        let faults = FaultLogEntry.Level.allCases.filter(FaultLogScan.isFault)
        #expect(faults == [.error, .fault])
    }

    @Test func scanCountsEveryDauLineAndKeepsFaultsOnly() {
        var scan = FaultLogScan(subsystemPrefix: prefix)
        let inputMethod = prefix + ".inputmethod.Dau"
        let lines = [
            entry(prefix, .notice),
            entry(prefix, .error, "event=install-copy-failed"),
            entry(inputMethod, .notice),
            entry(inputMethod, .notice),
            entry(inputMethod, .fault, "event=settings-decode-failed"),
            entry("com.apple.TextInput", .fault),
            entry(prefix + "x", .error),
        ]
        for line in lines { scan.add(line) }
        #expect(
            scan.counts == [
                prefix: [.notice: 1, .error: 1], inputMethod: [.notice: 2, .fault: 1],
            ])
        #expect(
            scan.faults.map(\.message) == [
                "event=install-copy-failed", "event=settings-decode-failed",
            ])
    }

    @Test func summaryNamesTheStoreErrorByDomainAndCode() {
        let error = NSError(
            domain: "OSLogErrorDomain", code: 9, userInfo: [NSFilePathErrorKey: "/private/x"])
        let text = FaultLogCommand.summary(
            prefix: prefix, since: Date(timeIntervalSince1970: 0), result: .failure(error))
        #expect(text.contains("store: failed domain=OSLogErrorDomain code=9"))
        #expect(!text.contains("/private/x"))
    }

    @Test func summaryListsCountsThenFaults() {
        var scan = FaultLogScan(subsystemPrefix: prefix)
        scan.add(entry(prefix, .notice))
        scan.add(entry(prefix, .error, "event=report-open-failed"))
        let text = FaultLogCommand.summary(
            prefix: prefix, since: Date(timeIntervalSince1970: 0), result: .success(scan))
        #expect(
            text == """
                write-fault-log
                prefix: com.example.dau
                since: 1970-01-01T00:00:00Z
                store: opened
                counts (subsystem level count):
                com.example.dau notice 1
                com.example.dau error 1
                faults: 1
                1970-01-01T00:00:00Z error com.example.dau install event=report-open-failed

                """)
    }

    @Test func outputPathMustFollowTheFlagAndBeAbsolute() {
        #expect(
            FaultLogCommand.outputPath(["Dau", "--write-fault-log", "/tmp/out.txt"])
                == "/tmp/out.txt")
        #expect(FaultLogCommand.outputPath(["Dau", "--write-fault-log", "out.txt"]) == nil)
        #expect(FaultLogCommand.outputPath(["Dau", "--write-fault-log"]) == nil)
        #expect(FaultLogCommand.outputPath(["Dau"]) == nil)
    }
}
