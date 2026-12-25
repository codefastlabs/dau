import DauShared
import Foundation

/// `Dau --underline-rule <bundle ID> [on|off|none]`: prints an app's underline rule (D5), or stores
/// it as the "Apps" page does, without a window. The typing scripts use it to type a cell in the
/// mode they measure, then put the user's rule back. Run the binary directly, not through `open`,
/// so the line and the status reach the caller.
enum UnderlineRuleCommand {
    static let flag = "--underline-rule"

    /// What is stored for an app.
    enum Rule: String, CaseIterable, Sendable {
        case on, off
        /// No rule: Dấu replaces in place (D13).
        case absent = "none"
    }

    enum Request: Equatable, Sendable {
        case read(bundleID: String)
        case store(Rule, bundleID: String)
        case unreadable
    }

    /// The exit statuses; 2 means an unreadable command line, as in `ReconcileCommand`.
    enum Status: Int32, Sendable {
        case done = 0
        case failed = 1
        case unreadable = 2
    }

    struct Report: Equatable, Sendable {
        let status: Status
        /// "underline-rule: <rule>" when done: the rule stored now.
        let line: String
    }

    /// The request in the arguments (the first is the program); nil without the flag.
    static func request(_ arguments: [String]) -> Request? {
        let arguments = arguments.dropFirst()
        guard let index = arguments.firstIndex(of: flag) else { return nil }
        let values = Array(arguments[arguments.index(after: index)...])
        guard let bundleID = values.first, !bundleID.isEmpty, !bundleID.hasPrefix("-") else {
            return .unreadable
        }
        switch values.count {
        case 1: return .read(bundleID: bundleID)
        case 2:
            guard let rule = Rule(rawValue: values[1]) else { return .unreadable }
            return .store(rule, bundleID: bundleID)
        default: return .unreadable
        }
    }

    /// `store` is nil without an App Group: the input method would not see a rule saved elsewhere.
    static func run(_ request: Request, in store: SettingsStore?) -> Report {
        let (bundleID, wanted): (String, Rule?)
        switch request {
        case .unreadable:
            let rules = Rule.allCases.map(\.rawValue).joined(separator: "|")
            return Report(status: .unreadable, line: "usage: Dau \(flag) <bundle ID> [\(rules)]")
        case .read(let id): (bundleID, wanted) = (id, nil)
        case .store(let rule, let id): (bundleID, wanted) = (id, rule)
        }
        guard let store else {
            return Report(status: .failed, line: "underline-rule: failed: no App Group")
        }
        if let wanted, wanted != rule(for: bundleID, in: store) {
            save(wanted, for: bundleID, in: store)
            // Hands the write to cfprefsd before the process exits. Its result says nothing: false
            // comes back for this suite when the write went through too (Architecture.md,
            // "DauShared").
            store.defaults.synchronize()
        }
        let stored = rule(for: bundleID, in: store)
        guard wanted == nil || wanted == stored else {
            return Report(status: .failed, line: "underline-rule: failed: still \(stored.rawValue)")
        }
        return Report(status: .done, line: "underline-rule: \(stored.rawValue)")
    }

    /// Runs the command if `arguments` contain the flag; never returns in that case.
    static func runIfRequested(_ arguments: [String] = CommandLine.arguments) {
        guard let request = request(arguments) else { return }
        let report = run(request, in: .appGroup())
        if report.status == .unreadable {
            FileHandle.standardError.write(Data((report.line + "\n").utf8))
        } else {
            print(report.line)
        }
        exit(report.status.rawValue)
    }

    private static func rule(for bundleID: String, in store: SettingsStore) -> Rule {
        guard let rule = store.load().rule(for: bundleID) else { return .absent }
        return rule.underline ? .on : .off
    }

    private static func save(_ rule: Rule, for bundleID: String, in store: SettingsStore) {
        var settings = store.load()
        switch rule {
        case .absent: settings.removeRule(for: bundleID)
        case .on, .off:
            var changed = settings.rule(for: bundleID) ?? AppRule(bundleID: bundleID)
            changed.underline = rule == .on
            settings.upsert(changed)
        }
        // Saved defaults would keep this Mac on them when a later version has others.
        if settings == .defaults { store.removeSaved() } else { store.save(settings) }
    }
}
