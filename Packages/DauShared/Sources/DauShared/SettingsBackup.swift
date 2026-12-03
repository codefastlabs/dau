import Foundation

/// A copy of everything Dấu stores in the App Group, kept in the host app's own defaults
/// with the group it came from, so the settings survive a change of signing team (D7,
/// "Chuyển danh tính ký"; the App Group carries the Team ID, D24).
///
/// The old group is never read directly: from macOS 15, reading another team's group
/// container can make macOS ask the user for permission.
public struct SettingsBackup: @unchecked Sendable {
    // @unchecked: `UserDefaults` is documented as thread-safe.

    public static let backupKey = "appGroupBackup"
    private static let groupField = "group"
    private static let valuesField = "values"

    /// The host app's own defaults.
    public let defaults: UserDefaults
    /// The App Group this build opens: where `record` copies from and `carryOver` writes to.
    public let groupIdentifier: String

    public init(defaults: UserDefaults, groupIdentifier: String) {
        self.defaults = defaults
        self.groupIdentifier = groupIdentifier
    }

    public struct Snapshot {
        public let groupIdentifier: String
        public let values: [String: Any]
    }

    /// nil when there is no readable copy.
    public var snapshot: Snapshot? {
        guard let stored = defaults.dictionary(forKey: Self.backupKey),
              let group = stored[Self.groupField] as? String, !group.isEmpty,
              let values = stored[Self.valuesField] as? [String: Any], !values.isEmpty else { return nil }
        return Snapshot(groupIdentifier: group, values: values)
    }

    /// Copies what `store` holds; an empty group leaves the copy for `carryOver`.
    public func record(_ store: SettingsStore) {
        let values = store.storedValues
        guard !values.isEmpty else { return }
        defaults.set([Self.groupField: groupIdentifier, Self.valuesField: values], forKey: Self.backupKey)
    }

    /// Deletes the copy; deleting the App Group's settings must call it, or another team's
    /// build would carry them over.
    public func remove() {
        defaults.removeObject(forKey: Self.backupKey)
    }

    /// Writes the copy into `store` when `SettingsCarryOver.decide` says so, and announces
    /// the change.
    @discardableResult
    public func carryOver(into store: SettingsStore) -> SettingsCarryOver {
        let copy = snapshot
        let decision = SettingsCarryOver.decide(groupHasSettings: !store.storedValues.isEmpty,
                                                copiedFrom: copy?.groupIdentifier,
                                                group: groupIdentifier)
        guard case .carriedOver = decision, let copy else { return decision }
        for key in SettingsStore.storedKeys {
            if let value = copy.values[key] { store.defaults.set(value, forKey: key) }
        }
        store.postChange()
        record(store)
        return decision
    }
}

/// What `SettingsBackup.carryOver` does with the copy at launch.
public enum SettingsCarryOver: Equatable, Sendable {
    case carriedOver(from: String)
    /// The group already holds Dấu's settings, which are never overwritten.
    case groupHasSettings
    case noCopy
    /// The group was emptied here, so its own copy is not brought back.
    case copyFromThisGroup

    /// Carry over only into an empty group, from a copy of another group.
    public static func decide(groupHasSettings: Bool, copiedFrom source: String?, group: String) -> SettingsCarryOver {
        if groupHasSettings { return .groupHasSettings }
        guard let source else { return .noCopy }
        if source == group { return .copyFromThisGroup }
        return .carriedOver(from: source)
    }
}
