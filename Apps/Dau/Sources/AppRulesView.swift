import AppKit
import SwiftUI
import DauShared

/// "Apps" (mockup "SettingsApps"): the stored app rules (D5), and the suggested apps of the
/// compatibility list, turned on only by the user's click (D13).
struct AppRulesView: View {
    @Environment(SettingsModel.self) private var model
    @State private var query = ""
    @State private var isAdding = false
    @State private var installedSuggestions = AppDirectory.installedSuggestions(in: .empty)
    @FocusState private var focusedRule: String?

    /// Installed suggested apps without a stored rule.
    private var suggestions: [AppRule] {
        model.settings.suggestions(from: model.compatibility,
                                   isInstalled: installedSuggestions.contains)
    }

    private func matching(_ rules: [AppRule]) -> [AppRule] {
        let query = query.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return rules }
        return rules.filter {
            AppDirectory.name(for: $0).searchContains(query) || $0.bundleID.searchContains(query)
        }
    }

    var body: some View {
        let rules = model.settings.appRules
        let visibleRules = matching(rules)
        let visibleSuggestions = matching(suggestions)
        SettingsPage(search: $query, searchPrompt: Text("Search apps"),
                     add: HeaderAdd(label: String(localized: "Add App"), action: { isAdding = true })) {
            Section(header: Text("App rules")) {
                if rules.isEmpty {
                    Text("No app rules yet. Click + to add one.")
                        .layoutProbe("firstRow")
                } else if visibleRules.isEmpty {
                    Text("No matching apps.")
                        .layoutProbe("firstRow")
                } else {
                    ForEach(visibleRules) { rule in
                        AppRuleRow(rule: rule)
                            .layoutProbe(rule.id == visibleRules.first?.id ? "firstRow" : "ruleRow-\(rule.bundleID)")
                            .focusable()
                            .focused($focusedRule, equals: rule.bundleID)
                            .onTapGesture { focusedRule = rule.bundleID }
                            .onDeleteCommand { remove(rule) }
                            .contextMenu {
                                Button("Remove Rule", role: .destructive) { remove(rule) }
                            }
                            .accessibilityActions {
                                Button("Remove Rule") { remove(rule) }
                            }
                    }
                }
            }

            if !visibleSuggestions.isEmpty {
                Section {
                    ForEach(visibleSuggestions) { suggestion in
                        SuggestionRow(suggestion: suggestion) {
                            model.settings.acceptSuggestion(suggestion)
                        }
                    }
                } header: {
                    // N5, D13: says when to choose underline, not that it always helps.
                    SectionHeader(
                        title: Text("Suggested"),
                        description: Text("Text may come out wrong in apps labeled “Suggested” unless underline is on. Choose “Underline” only if an app garbles text as you type."))
                }
            }
        }
        .onAppear {
            installedSuggestions = AppDirectory.installedSuggestions(in: model.compatibility)
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            installedSuggestions = AppDirectory.installedSuggestions(in: model.compatibility)
        }
        .sheet(isPresented: $isAdding) {
            AddAppRuleSheet()
        }
    }

    private func remove(_ rule: AppRule) {
        model.settings.removeRule(for: rule.bundleID)
        if focusedRule == rule.bundleID { focusedRule = nil }
    }
}

/// One stored rule with its underline popup (D5); removed with the context menu or the
/// Delete key while focused.
struct AppRuleRow: View {
    @Environment(SettingsModel.self) private var model
    let rule: AppRule

    var body: some View {
        let name = AppDirectory.name(for: rule)
        LabeledContent {
            Picker(selection: Self.underline(of: rule, in: model)) {
                Text("No Underline").tag(false)
                Text("Underline").tag(true)
            } label: {
                Text("Underline while typing in \(name)")
            }
            .labelsHidden()
            .pickerStyle(.menu)
            .fixedSize()
        } label: {
            HStack(spacing: 8) {
                AppIcon(bundleID: rule.bundleID, size: AppIcon.singleLine)
                Text(verbatim: name)
                    .lineLimit(1)
                if rule.source == .suggested {
                    Chip(Text("Suggested"), height: 20, fontSize: 11)
                }
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(verbatim: name))
    }

}

extension AppRuleRow {
    /// The popup's selection as a key-path binding (`ReleaseChannelRow.body`). The stored
    /// rule keeps its place and source whatever the choice (D13).
    static func underline(of rule: AppRule, in model: SettingsModel) -> Binding<Bool> {
        @Bindable var model = model
        return $model.settings[underline: rule.bundleID, fallback: rule.underline]
    }
}

/// One suggestion with "Turn On Underline", which stores the rule. The list's per-app notes
/// are for maintainers and are not shown (N5).
struct SuggestionRow: View {
    let suggestion: AppRule
    let accept: () -> Void

    var body: some View {
        let name = AppDirectory.name(for: suggestion)
        LabeledContent {
            Button("Turn On Underline", action: accept)
                .accessibilityLabel(Text("Turn on underline for \(name)"))
        } label: {
            HStack(spacing: 8) {
                AppIcon(bundleID: suggestion.bundleID, size: AppIcon.twoLine)
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: name)
                        .lineLimit(1)
                    Subtitle(Text("Text may come out wrong without underline"))
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(verbatim: name))
    }
}

/// An app's icon, hidden from VoiceOver since the row reads the name. Sizes as System
/// Settings' app rows, one-line and with a secondary line
/// (docs/internal/research/SystemSettingsReference.md, "Icon ứng dụng trong hàng").
struct AppIcon: View {
    static let singleLine: CGFloat = 24
    static let twoLine: CGFloat = 32

    let bundleID: String
    let size: CGFloat

    var body: some View {
        Image(nsImage: AppDirectory.icon(for: bundleID))
            .resizable()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

/// Names and icons of installed apps, through Launch Services.
@MainActor
enum AppDirectory {
    static func url(for bundleID: String) -> URL? {
        NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID)
    }

    nonisolated static func name(at url: URL) -> String {
        FileManager.default.displayName(atPath: url.path)
            .replacingOccurrences(of: ".app", with: "", options: [.anchored, .backwards])
    }

    /// The installed app's name, else the rule's, else the bundle ID.
    static func name(for rule: AppRule) -> String {
        if let url = url(for: rule.bundleID) { return name(at: url) }
        return rule.displayName ?? rule.bundleID
    }

    /// The suggested bundle IDs of `list` that are installed on this Mac.
    static func installedSuggestions(in list: CompatibilityList) -> Set<String> {
        Set(list.suggestedBundleIDs.filter { url(for: $0) != nil })
    }

    static func icon(for bundleID: String) -> NSImage {
        if let url = url(for: bundleID) {
            return NSWorkspace.shared.icon(forFile: url.path)
        }
        return NSWorkspace.shared.icon(for: .application)
    }
}
