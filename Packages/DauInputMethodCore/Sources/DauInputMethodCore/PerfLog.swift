import Foundation
import os

/// Per-key timing for D11 and D42, logged in Debug builds only (D8).
///
/// A line holds only numbers, fixed words and the client's bundle ID, never typed or read
/// text. Release builds log nothing per key and emit no signposts: per-key times and apps
/// are typing metadata that anyone running code as the user could switch on with
/// `defaults write` and read with `log show`, without the Input Monitoring permission a
/// keylogger needs.
public struct PerfLog {
    public static let subsystem = Bundle.main.bundleIdentifier ?? "DauInputMethod"
    static let logger = Logger(subsystem: subsystem, category: "perf")
    #if DEBUG
    public static let signposter = OSSignposter(subsystem: subsystem, category: "perf")
    #else
    public static let signposter = OSSignposter.disabled
    #endif

    /// What the key did. Raw values are parsed by `scripts/perf/perf-report.sh`.
    public enum Kind: String {
        /// The engine left the key unchanged: inserted at the caret (N3), or sent to the app
        /// (⌫, and Return or Tab with nothing to restore).
        case pass
        /// `selectedRange` then `insertText(_:replacementRange:)`.
        case replace
        /// `insertText` at the caret without `selectedRange`.
        case insert
        /// `selectedRange` disagreed with the expected position (D11): engine reset.
        case mismatch
        /// `selectedRange` returned `NSNotFound`: engine reset.
        case unsupported
        /// Shortcut, navigation key or mouse click: engine reset (D4).
        case reset
        /// Underline mode (D13): `setMarkedText` with the word.
        case mark
        /// Underline mode (D13): `insertText` of the marked word, or of a character typed
        /// with no word shown.
        case commit
        /// D20: the word before the cursor was read and seeded, and the key replaced it.
        case seed
        /// D20: a word was seeded but the key does not apply to it ("viet" + j), so it went
        /// in as `pass`.
        case seedPass = "seed_pass"
        /// D20: nothing to seed, or a letter that does not join the word read (D20, "Chữ cái
        /// gõ sát chữ có sẵn"); handled as the first key of a word.
        case seedNone = "seed_none"
        /// N3 "Ngoại lệ gõ đè vùng chọn": the key went to the app, which replaces the
        /// selection.
        case overtype
        /// D20 "Từ hệ thống vừa sửa": the word read already is what the key makes of the
        /// input method's last word; nothing sent, the key consumed.
        case seedKept = "seed_kept"
        /// D11 "Dựng lại khi lệch": after a mismatch the word before the cursor was read and
        /// seeded, and the key replaced it.
        case resync
        /// As `resync`, but the key does not apply to the word read, so it went in as `pass`.
        case resyncPass = "resync_pass"
        /// D11 "App trả lời chậm": the text read proved the answer late; replaced at the
        /// followed position.
        case late
        /// As `late` without a proof, at the first replacement of a word
        /// (`InPlaceComposer.replaceIfLate`).
        case lateGuess = "late_guess"
        /// As `late`, reusing the last proof (`CursorTracker.isStillProvedLate`).
        case lateSame = "late_same"
        /// As `late`, for a burst answer from before every remembered edit
        /// (`CursorTracker.FollowedText.isBeforeHistory`).
        case lateBurst = "late_burst"
    }

    /// Off unless set, in Debug builds too. Set in the global domain, which a shell can write
    /// and the sandboxed input method reads; read when a client session starts.
    static let defaultsKey = "DauPerfLog"
    public let enabled: Bool

    public init() {
        #if DEBUG
        enabled = UserDefaults.standard.bool(forKey: Self.defaultsKey)
        #else
        enabled = false
        #endif
    }

    @inlinable @inline(__always) public static func now() -> UInt64 {
        clock_gettime_nsec_np(CLOCK_UPTIME_RAW)
    }

    /// `NSEvent.timestamp` (seconds since boot, the clock of `now()`) in ns, or 0 when IMK
    /// passed a negative, NaN or huge value (D18).
    public static func eventNs(_ timestamp: TimeInterval) -> UInt64 {
        guard timestamp.isFinite, timestamp > 0, timestamp < 1e9 else { return 0 }
        return UInt64(timestamp * 1e9)
    }

    /// Logs one key; each duration is -1 when that call was not made.
    ///
    /// - Parameters:
    ///   - startNs: `now()` when `handle` started (`t_ns`).
    ///   - eventNs: the event's own time (`ev_ns`, `eventNs(_:)`), 0 if unknown.
    ///   - insertTextNs: the `insertText` call, or `setMarkedText` for `mark`.
    ///   - readNs: the `attributedSubstring` call.
    ///   - extra: more fields, each ` name=value` with a leading space; numbers and fixed
    ///     words only (D8).
    public func record(_ kind: Kind, startNs: UInt64, eventNs: UInt64, handleNs: UInt64,
                selectedRangeNs: Int64, insertTextNs: Int64,
                readNs: Int64 = -1, extra: String = "", app: String) {
        #if DEBUG
        guard enabled else { return }
        PerfLog.logger.notice(
            "key kind=\(kind.rawValue, privacy: .public) t_ns=\(startNs, privacy: .public) ev_ns=\(eventNs, privacy: .public) handle_ns=\(handleNs, privacy: .public) sel_ns=\(selectedRangeNs, privacy: .public) ins_ns=\(insertTextNs, privacy: .public) read_ns=\(readNs, privacy: .public) app=\(app, privacy: .public)\(extra, privacy: .public)"
        )
        #endif
    }

    /// Non-key events worth counting while testing (client changed, mode changed…).
    public func note(_ event: StaticString, app: String) {
        #if DEBUG
        guard enabled else { return }
        PerfLog.logger.notice("event name=\(String(describing: event), privacy: .public) app=\(app, privacy: .public)")
        #endif
    }
}
