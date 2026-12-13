import Foundation
import os
@testable import DauInputMethodCore
import Testing

/// Lines a `DiagnosticLog` wrote, in order.
private final class LineSink: Sendable {
    private let lock = OSAllocatedUnfairLock<[DiagnosticLog.Line]>(initialState: [])
    var lines: [DiagnosticLog.Line] { lock.withLock { $0 } }
    var texts: [String] { lines.map(\.text) }
    var write: @Sendable (DiagnosticLog.Line) -> Void { { line in self.lock.withLock { $0.append(line) } } }
}

/// A value shared between test threads.
private final class Shared<Value: Sendable>: Sendable {
    private let lock: OSAllocatedUnfairLock<Value>
    init(_ value: Value) { lock = OSAllocatedUnfairLock(initialState: value) }
    var value: Value { lock.withLock { $0 } }
    func update(_ body: @Sendable (inout Value) -> Void) { lock.withLock { body(&$0) } }
}

/// The value of ` name=` in `line`, nil when absent.
private func field(_ name: String, in line: String) -> String? {
    line.split(separator: " ").first { $0.hasPrefix(name + "=") }.map { String($0.dropFirst(name.count + 1)) }
}

private func number(_ name: String, in line: String) -> UInt64? {
    field(name, in: line).flatMap { UInt64($0) }
}

private func takeAll(_ ring: TraceRing<Int>, limit: Int = 64) -> [TraceRing<Int>.Slot] {
    let buffer = UnsafeMutablePointer<TraceRing<Int>.Slot>.allocate(capacity: limit)
    defer { buffer.deallocate() }
    var out: [TraceRing<Int>.Slot] = []
    while true {
        let n = ring.take(into: buffer, limit: limit)
        if n == 0 { break }
        for i in 0..<n { out.append((buffer + i).move()) }
        ring.didWrite(n)
    }
    return out
}

private func trace(_ kind: PerfLog.Kind, startNs: UInt64, inPlace: KeyTrace.InPlace? = nil) -> KeyTrace {
    KeyTrace(kind: kind, app: "com.example.app", startNs: startNs, eventNs: 7, handleEndNs: startNs + 500,
             calls: ClientCallTimeline(), inPlace: inPlace)
}

private func isBalanced(_ c: TraceRing<Int>.Counters) -> Bool {
    c.created == c.written + c.dropped + c.pending
}

/// Runs `bodies` on threads of their own and waits for all of them.
private func runConcurrently(_ bodies: [@Sendable () -> Void]) {
    let group = DispatchGroup()
    for body in bodies {
        group.enter()
        Thread.detachNewThread {
            body()
            group.leave()
        }
    }
    group.wait()
}

@Suite("TraceRing")
struct TraceRingTests {
    @Test("records come out in order, with seq counting from 1")
    func fifoAndSeq() {
        let ring = TraceRing<Int>(capacity: 8)
        for v in 10..<15 { #expect(ring.append(v, atNs: 0) == .stored(seq: UInt64(v - 9))) }
        let slots = takeAll(ring)
        #expect(slots.map(\.element) == [10, 11, 12, 13, 14])
        #expect(slots.map(\.seq) == [1, 2, 3, 4, 5])
    }

    @Test("a full ring drops new records and keeps the old ones; seq shows the gap")
    func dropsWhenFull() {
        let ring = TraceRing<Int>(capacity: 4)
        let results = (0..<6).map { ring.append($0, atNs: 0) }
        #expect(results == [.stored(seq: 1), .stored(seq: 2), .stored(seq: 3), .stored(seq: 4),
                            .dropped(seq: 5), .dropped(seq: 6)])
        #expect(ring.counters().dropped == 2)
        #expect(takeAll(ring).map(\.element) == [0, 1, 2, 3])
        #expect(ring.append(100, atNs: 0) == .stored(seq: 7))
    }

    @Test("batches wrap around the end of the storage")
    func batchesWrap() {
        let ring = TraceRing<Int>(capacity: 4)
        for v in 0..<3 { ring.append(v, atNs: 0) }
        #expect(takeAll(ring, limit: 2).map(\.element) == [0, 1, 2])
        for v in 3..<7 { ring.append(v, atNs: 0) }
        #expect(takeAll(ring, limit: 3).map(\.element) == [3, 4, 5, 6])
        #expect(ring.counters().pending == 0)
    }

    @Test("created is written plus dropped plus pending, also with records taken but not written")
    func countersInvariant() {
        let ring = TraceRing<Int>(capacity: 4)
        for v in 0..<6 { ring.append(v, atNs: 0) }
        let buffer = UnsafeMutablePointer<TraceRing<Int>.Slot>.allocate(capacity: 2)
        defer { buffer.deallocate() }
        let n = ring.take(into: buffer, limit: 2)
        var c = ring.counters()
        #expect(c.created == 6 && c.dropped == 2 && c.written == 0 && c.pending == 4)
        buffer.deinitialize(count: n)
        ring.didWrite(n)
        c = ring.counters()
        #expect(isBalanced(c))
        #expect(c.written == 2 && c.pending == 2)
    }

    @Test("drain check: idle once no record came for the idle time, else half full")
    func shouldDrain() {
        let ring = TraceRing<Int>(capacity: 8)
        #expect(ring.shouldDrain(nowNs: 1_000, idleNs: 100) == .notYet)
        ring.append(1, atNs: 1_000)
        #expect(ring.counters().lastAppendNs == 1_000)
        #expect(ring.shouldDrain(nowNs: 1_050, idleNs: 100) == .notYet)
        #expect(ring.shouldDrain(nowNs: 1_100, idleNs: 100) == .idle)
        for v in 2...4 { ring.append(v, atNs: 2_000) }
        #expect(ring.shouldDrain(nowNs: 2_000, idleNs: 100) == .halfFull)
        #expect(ring.withLockHeld { ring.shouldDrain(nowNs: 2_000, idleNs: 100) } == .busy)
    }

    @Test("a producer that finds the lock held waits, and the wait is counted")
    func contention() {
        let ring = TraceRing<Int>(capacity: 4)
        let waiting = DispatchSemaphore(value: 0)
        let done = DispatchSemaphore(value: 0)
        ring.willWaitForLock = { waiting.signal() }
        ring.withLockHeld {
            Thread.detachNewThread {
                ring.append(1, atNs: 0)
                done.signal()
            }
            waiting.wait()
        }
        done.wait()
        let c = ring.counters()
        #expect(c.lockContended == 1)
        #expect(c.lockWaitMaxNs <= c.lockWaitTotalNs)
        #expect(takeAll(ring).map(\.element) == [1])
    }

    @Test("one producer, one consumer and an observer: every record written once or dropped, in order")
    func producerConsumer() {
        let total = 20_000
        let ring = TraceRing<Int>(capacity: 16)
        let producerDone = Shared(false)
        let appended = Shared<[TraceRing<Int>.AppendResult]>([])
        let taken = Shared<[TraceRing<Int>.Slot]>([])
        let unbalanced = Shared(0)
        runConcurrently([
            {
                var results: [TraceRing<Int>.AppendResult] = []
                results.reserveCapacity(total)
                for v in 0..<total { results.append(ring.append(v, atNs: UInt64(v))) }
                let final = results
                appended.update { $0 = final }
                producerDone.update { $0 = true }
            },
            {
                let buffer = UnsafeMutablePointer<TraceRing<Int>.Slot>.allocate(capacity: 5)
                defer { buffer.deallocate() }
                var out: [TraceRing<Int>.Slot] = []
                while true {
                    let finished = producerDone.value
                    let n = ring.take(into: buffer, limit: 5)
                    for i in 0..<n { out.append((buffer + i).move()) }
                    ring.didWrite(n)
                    if n == 0, finished { break }
                }
                let final = out
                taken.update { $0 = final }
            },
            {
                while !producerDone.value {
                    if !isBalanced(ring.counters()) { unbalanced.update { $0 += 1 } }
                }
            },
        ])
        let c = ring.counters()
        #expect(unbalanced.value == 0)
        #expect(isBalanced(c) && c.pending == 0)
        #expect(c.created == UInt64(total))

        var storedSeqOfValue: [Int: UInt64] = [:]
        var dropped = Set<UInt64>()
        for (value, result) in appended.value.enumerated() {
            switch result {
            case .stored(let seq): storedSeqOfValue[value] = seq
            case .dropped(let seq): dropped.insert(seq)
            }
        }
        let written = taken.value
        #expect(written.count == storedSeqOfValue.count)
        #expect(UInt64(dropped.count) == c.dropped)
        #expect(zip(written, written.dropFirst()).allSatisfy { $0.seq < $1.seq && $0.element < $1.element })
        #expect(written.allSatisfy { storedSeqOfValue[$0.element] == $0.seq })
        let writtenSeqs = Set(written.map(\.seq))
        #expect(writtenSeqs.isDisjoint(with: dropped))
        #expect(writtenSeqs.union(dropped) == Set(1...c.created))
    }

    @Test("under concurrent checks, a full ring keeps its first records and drops the rest")
    func fullUnderConcurrency() {
        let ring = TraceRing<Int>(capacity: 32)
        let producerDone = Shared(false)
        let unbalanced = Shared(0)
        runConcurrently([
            {
                for v in 0..<1_000 { ring.append(v, atNs: UInt64(v)) }
                producerDone.update { $0 = true }
            },
            {
                while !producerDone.value {
                    _ = ring.shouldDrain(nowNs: 0, idleNs: .max)
                    if !isBalanced(ring.counters()) { unbalanced.update { $0 += 1 } }
                }
            },
        ])
        #expect(unbalanced.value == 0)
        let c = ring.counters()
        #expect(c.created == 1_000 && c.dropped == 968 && c.pending == 32)
        let slots = takeAll(ring)
        #expect(slots.map(\.element) == Array(0..<32))
        #expect(slots.map(\.seq) == (1...32).map { UInt64($0) })
    }
}

@Suite("ClientCallTimeline")
struct ClientCallTimelineTests {
    @Test("keeps the first eight calls, counts the rest, and the last duration of each kind")
    func overflow() {
        var t = ClientCallTimeline()
        for i in 0..<10 { t.record(.selectedRange, startNs: UInt64(i * 100), endNs: UInt64(i * 100 + i)) }
        t.record(.insertText, startNs: 5_000, endNs: 5_040)
        #expect(t.count == ClientCallTimeline.capacity)
        #expect(t.overflow == 3)
        #expect(t[7] == .init(call: .selectedRange, startNs: 700, endNs: 707))
        #expect(t.selectedRangeNs == 9)
        #expect(t.insertNs == 40)
        #expect(t.readNs == -1 && t.probeNs == -1 && t.waitNs == -1)
    }

    @Test("pauses add to slept time; the wait runs from the first pause to the last ask")
    func pauses() {
        var t = ClientCallTimeline()
        t.record(.selectedRange, startNs: 0, endNs: 10)
        t.notePause(startNs: 100, endNs: 1_100)
        t.record(.selectedRange, startNs: 1_100, endNs: 1_120)
        t.notePause(startNs: 1_200, endNs: 2_200)
        t.record(.selectedRange, startNs: 2_200, endNs: 2_230)
        #expect(t.sleptNs == 2_000)
        #expect(t.waitNs == 2_130)
        #expect(t.selectedRangeNs == 30)
    }
}

@Suite("DiagnosticLog")
struct DiagnosticLogTests {
    @Test("drainNow writes keys, notes and handle tails in order, then a summary with nothing pending")
    func drainInOrder() {
        let sink = LineSink()
        let log = DiagnosticLog(capacity: 16, batchCapacity: 3, sink: sink.write)
        log.append(.key(trace(.pass, startNs: 1_000)), atNs: 1_000)
        log.append(.handleTail(HandleTailTrace(keySeq: 1, atNs: 1_600)), atNs: 1_600)
        log.append(.note(NoteTrace(name: "activate", app: "com.example.app", atNs: 1_700)), atNs: 1_700)
        log.append(.key(trace(.insert, startNs: 2_000)), atNs: 2_000)
        log.drainNow(.request)

        let texts = sink.texts
        #expect(texts.count == 5)
        #expect(texts[0].hasPrefix("key kind=pass "))
        #expect(texts[1].hasPrefix("handle_tail key_seq=1 seq=2 handle_last_stmt_ns=1600 stored_ns="))
        #expect(texts[2].hasPrefix("event name=activate "))
        #expect(texts[3].hasPrefix("key kind=insert "))
        #expect(texts.prefix(4).map { field("seq", in: $0) } == ["1", "2", "3", "4"])
        #expect(!texts[1].contains(" key kind="))
        let summary = texts[4]
        #expect(summary.hasPrefix("drain trigger=request drain_index=1 "))
        #expect(field("pending_at_start", in: summary) == "4")
        #expect(field("last_append_ns", in: summary) == "2000")
        #expect(field("first_seq", in: summary) == "1")
        #expect(field("last_seq", in: summary) == "4")
        #expect(field("created", in: summary) == "4")
        #expect(field("written", in: summary) == "4")
        #expect(field("dropped", in: summary) == "0")
        #expect(field("pending", in: summary) == "0")
        #expect(field("batch", in: summary) == "4")
        #expect(field("contended_delta", in: summary) == "0")
        #expect(field("thread", in: summary) == (Thread.isMainThread ? "main" : "worker"))
        #expect(number("at_ns", in: summary) != nil)
        #expect(field("prev_return_ns", in: summary) == nil && field("last_return_ns", in: summary) == nil)
    }

    @Test("records dropped by a full ring are counted in the summary")
    func dropsCounted() {
        let sink = LineSink()
        let log = DiagnosticLog(capacity: 2, batchCapacity: 2, sink: sink.write)
        for i in 0..<5 { log.append(.key(trace(.pass, startNs: UInt64(i))), atNs: UInt64(i)) }
        log.drainNow(.deactivate)
        let summary = sink.texts.last ?? ""
        #expect(field("created", in: summary) == "5")
        #expect(field("written", in: summary) == "2")
        #expect(field("dropped", in: summary) == "3")
        #expect(field("pending", in: summary) == "0")
    }

    @Test("back-to-back drains: the second writes nothing, and the index counts both")
    func backToBack() {
        let sink = LineSink()
        let log = DiagnosticLog(capacity: 4, sink: sink.write)
        log.append(.key(trace(.pass, startNs: 1)), atNs: 1)
        log.drainNow(.quit)
        log.drainNow(.quit)
        let texts = sink.texts
        #expect(texts.count == 3)
        #expect(field("drain_index", in: texts[2]) == "2")
        #expect(field("batch", in: texts[2]) == "0")
        #expect(field("first_seq", in: texts[2]) == "-1" && field("last_seq", in: texts[2]) == "-1")
        #expect(field("written", in: texts[2]) == "1")
    }

    @Test("the timer drains as idle once the producer pauses, as half full while it does not")
    func timerTriggers() {
        let sink = LineSink()
        let log = DiagnosticLog(capacity: 4, sink: sink.write)
        log.fireTimer(nowNs: 10)
        #expect(sink.texts.isEmpty)
        log.append(.key(trace(.pass, startNs: 100)), atNs: 100)
        log.fireTimer(nowNs: 100 + DiagnosticLog.idleNs)
        log.append(.key(trace(.pass, startNs: 200)), atNs: 200)
        log.append(.key(trace(.pass, startNs: 201)), atNs: 201)
        log.fireTimer(nowNs: 201)
        let summaries = sink.texts.filter { $0.hasPrefix("drain ") }
        #expect(summaries.map { field("trigger", in: $0) } == ["idle", "half_full"])
    }

    @Test("keys and handle tails written while drains and timer checks race: each once, in order")
    func concurrentDrains() {
        let total = 6_000
        let sink = LineSink()
        let log = DiagnosticLog(capacity: 32, batchCapacity: 8, sink: sink.write)
        let producerDone = Shared(false)
        let appendedDropped = Shared<Set<UInt64>>([])
        let tailsOfStoredKeys = Shared<[UInt64: UInt64]>([:])
        runConcurrently([
            {
                var dropped = Set<UInt64>()
                var tails: [UInt64: UInt64] = [:]
                for i in 0..<total {
                    switch log.append(.key(trace(.pass, startNs: UInt64(i))), atNs: UInt64(i)) {
                    case .dropped(let seq): dropped.insert(seq)
                    case .stored(let keySeq):
                        switch log.append(.handleTail(HandleTailTrace(keySeq: keySeq, atNs: UInt64(i))), atNs: UInt64(i)) {
                        case .stored(let seq): tails[seq] = keySeq
                        case .dropped(let seq): dropped.insert(seq)
                        }
                    }
                }
                let (finalDropped, finalTails) = (dropped, tails)
                appendedDropped.update { $0 = finalDropped }
                tailsOfStoredKeys.update { $0 = finalTails }
                producerDone.update { $0 = true }
            },
            { while !producerDone.value { log.drainNow(.request) } },
            { while !producerDone.value { log.fireTimer(nowNs: .max) } },
        ])
        log.drainNow(.request)

        let texts = sink.texts
        let records = texts.filter { $0.hasPrefix("key kind=") || $0.hasPrefix("handle_tail ") }
        let seqs = records.compactMap { number("seq", in: $0) }
        #expect(seqs.count == records.count)
        #expect(zip(seqs, seqs.dropFirst()).allSatisfy { $0 < $1 })
        let summaries = texts.filter { $0.hasPrefix("drain ") }
        #expect(summaries.allSatisfy { line in
            let (c, w, d, p) = (number("created", in: line), number("written", in: line),
                                number("dropped", in: line), number("pending", in: line))
            return c != nil && c == (w ?? 0) + (d ?? 0) + (p ?? 0)
        })
        #expect(summaries.map { number("drain_index", in: $0) } == (1...summaries.count).map { UInt64($0) })
        let last = summaries.last ?? ""
        #expect(field("pending", in: last) == "0")
        let created = number("created", in: last) ?? 0
        let dropped = appendedDropped.value
        #expect(number("dropped", in: last) == UInt64(dropped.count))
        #expect(number("written", in: last) == UInt64(seqs.count))
        #expect(Set(seqs).isDisjoint(with: dropped))
        #expect(Set(seqs).union(dropped) == Set(1...created))
        // Each handle tail names a key that was stored, and is written after it.
        let tails = tailsOfStoredKeys.value
        let keySeqs = Set(records.filter { $0.hasPrefix("key kind=") }.compactMap { number("seq", in: $0) })
        #expect(records.filter { $0.hasPrefix("handle_tail ") }.allSatisfy { line in
            guard let seq = number("seq", in: line), let keySeq = number("key_seq", in: line) else { return false }
            return tails[seq] == keySeq && keySeqs.contains(keySeq) && keySeq < seq
        })
    }
}

@Suite("DiagnosticFormat")
struct DiagnosticFormatTests {
    @Test("key line: the fields the scripts read, the times, and the calls")
    func keyLine() {
        var calls = ClientCallTimeline()
        calls.record(.selectedRange, startNs: 1_100, endNs: 1_150)
        calls.record(.insertText, startNs: 1_200, endNs: 1_260)
        var t = KeyTrace(kind: .replace, app: "com.example.app", startNs: 1_000, eventNs: 900, handleEndNs: 1_300,
                         calls: calls, inPlace: nil)
        t.seq = 42
        t.captureStartNs = 1_310
        t.captureEndNs = 1_330
        let line = DiagnosticFormat.keyLine(t)
        #expect(line.hasPrefix("key kind=replace t_ns=1000 ev_ns=900 handle_ns=300 sel_ns=50 ins_ns=60 read_ns=-1 app=com.example.app "))
        #expect(field("typed_read", in: line) == "none")
        #expect(field("probe_ns", in: line) == "-1")
        #expect(field("seq", in: line) == "42")
        #expect(field("handle_end_ns", in: line) == "1300")
        #expect(field("capture_start_ns", in: line) == "1310")
        #expect(field("capture_end_ns", in: line) == "1330")
        #expect(field("prev_return_ns", in: line) == nil)
        #expect(field("calls", in: line) == "sel:1100:1150,ins:1200:1260")
        #expect(field("calls_overflow", in: line) == "0")
        #expect(field("slept_ns", in: line) == "0")
    }

    @Test("replace line: positions and proof fields, no extra client answer")
    func replaceLine() {
        var attempt = InPlaceComposer.Attempt(deleteCount: 1, selection: NSRange(location: 11, length: 0),
                                              predictedCaret: 12, followedCaret: 12, insertedLength: 2)
        attempt.replacement = NSRange(location: 11, length: 1)
        attempt.keptEdits = 256
        attempt.droppedEdits = true
        attempt.oldestEditLocation = 3
        attempt.proofRejected = .typed
        attempt.proofReplayed = 5
        attempt.proofForm = .cache
        attempt.proofRead = 11
        attempt.readTailIsLast = 0
        var outcome = InPlaceComposer.Outcome(consumed: true, kind: .replace)
        outcome.attempt = attempt
        var t = trace(.replace, startNs: 0, inPlace: KeyTrace.InPlace(outcome))
        t.seq = 9
        let line = DiagnosticFormat.replaceLine(t) ?? ""
        #expect(line.hasPrefix("replace kind=replace del=1 sel=11,0 expected=12 known=12 rep=11,1 ins_len=2 "))
        #expect(field("after", in: line) == nil)
        #expect(field("after_expected", in: line) == nil)
        #expect(field("seq", in: line) == "9")
        #expect(field("kept", in: line) == "256")
        #expect(field("dropped_edits", in: line) == "1")
        #expect(field("oldest", in: line) == "3")
        #expect(field("reject", in: line) == "typed")
        #expect(field("replayed", in: line) == "5")
        #expect(field("form", in: line) == "b")
        #expect(field("read_len", in: line) == "11")
        #expect(field("read_tail_is_last", in: line) == "0")
        #expect(field("app", in: line) == "com.example.app")
    }

    @Test("no replace line for a key that tried no replacement")
    func noReplaceLine() {
        #expect(DiagnosticFormat.replaceLine(trace(.pass, startNs: 0)) == nil)
        let inPlace = KeyTrace.InPlace(InPlaceComposer.Outcome(consumed: true, kind: .insert))
        #expect(DiagnosticFormat.replaceLine(trace(.insert, startNs: 0, inPlace: inPlace)) == nil)
    }

    @Test("note and handle tail lines")
    func otherLines() {
        var n = NoteTrace(name: "deactivate", app: "com.example.app", atNs: 55)
        n.seq = 3
        #expect(DiagnosticFormat.noteLine(n) == "event name=deactivate app=com.example.app seq=3 t_ns=55")
        var h = HandleTailTrace(keySeq: 4, atNs: 70)
        h.seq = 5
        h.storedAtNs = 72
        #expect(DiagnosticFormat.handleTailLine(h) == "handle_tail key_seq=4 seq=5 handle_last_stmt_ns=70 stored_ns=72")
    }
}
