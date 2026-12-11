import AppKit
import os
import SwiftUI
import DauShared

/// "Report a Typing Problem" (artboard Report): "Open on GitHub" opens the prefilled issue
/// in the browser, where the user reviews and sends it (D8; `ProblemReport`). Built like
/// the add-rule sheet (D9).
struct ReportSheet: View {
    @Environment(SettingsModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    @State private var choices: [ReportedApp] = []
    @State private var appID: String?
    @State private var website = ""
    @State private var kind: ProblemReport.Kind = .missingText
    @State private var example = ""
    /// Nil until read; the section stays hidden while it has nothing to show.
    @State private var diagnostics: ReportDiagnostics?
    @State private var sendsFaults = true
    @State private var sendsCrashes = true
    @State private var showsFaults = true

    static let width: CGFloat = AddAppRuleSheet.width
    static let margin: CGFloat = AddAppRuleSheet.margin
    /// About seven lines: a longer log scrolls, so the sheet stays within its window.
    static let faultListMaxHeight: CGFloat = 120

    private var ui: SystemUINames { SystemUINames.system() }

    private var chosen: ReportedApp? { choices.first { $0.bundleID == appID } }

    private var report: ProblemReport {
        ProblemReport(
            app: chosen?.name ?? "",
            website: website,
            kind: kind,
            example: example,
            macOS: ProblemReport.macOSName(),
            dauVersion: AppVersion.reportVersion,
            typingMethod: model.settings.typingMethod.title,
            underline: ProblemReport.underlineName(model.settings, bundleID: chosen?.bundleID),
            appVersion: chosen?.version,
            dauFaults: sendsFaults ? diagnostics?.logText() : nil,
            inputMethodCrashes: sendsCrashes ? diagnostics?.crashText() : nil)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Report a Typing Problem")
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                Subtitle(Text("You review the report before it’s sent. Reports on GitHub are public."))
            }
            .padding([.horizontal, .top], Self.margin)
            Form {
                Section {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Image(systemName: "info.circle")
                            .foregroundStyle(.tint)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Can’t select Dấu in an app?")
                                .fontWeight(.semibold)
                            Subtitle(Self.logOutHint(logOut: ui.logOut))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .accessibilityElement(children: .combine)
                }
                Section {
                    Picker("App", selection: $appID) {
                        ForEach(choices) { app in
                            Text(verbatim: app.name).tag(Optional(app.bundleID))
                        }
                    }
                    TextField("Website", text: $website, prompt: Text("Optional"))
                    Picker("Problem", selection: $kind) {
                        ForEach(ProblemReport.Kind.allCases) { kind in
                            Text(verbatim: kind.title).tag(kind)
                        }
                    }
                    .pickerStyle(.segmented)
                    .modifier(FlexibleSegments())
                    TextField("What you typed", text: $example)
                } footer: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Included")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        Subtitle(Text("\(report.includedLine). Only what’s shown here is sent."))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                    // Capture check (h): the footer is not cut.
                    .layoutProbe("reportIncluded")
                }
                if let diagnostics, !diagnostics.isEmpty {
                    diagnosticsSection(diagnostics)
                }
            }
            .formStyle(.grouped)
            .scrollDisabled(true)
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(width: Self.width)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Open on GitHub", action: open)
                    .keyboardShortcut(.defaultAction)
                    .disabled(chosen == nil)
            }
        }
        .onAppear(perform: loadApps)
        .task { await loadDiagnostics() }
    }

    /// "Dấu’s Errors on This Mac": each row shows what its checkbox adds to the issue.
    private func diagnosticsSection(_ diagnostics: ReportDiagnostics) -> some View {
        Section {
            if let log = diagnostics.logText() {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .firstTextBaseline) {
                        Toggle(isOn: $sendsFaults) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Dấu’s Error Log")
                                Subtitle(Text(verbatim: diagnostics.logSummary))
                            }
                        }
                        .toggleStyle(.checkbox)
                        Spacer()
                        Button {
                            showsFaults.toggle()
                        } label: {
                            showsFaults
                                ? Text("Hide")
                                : Text("Show", comment: "Problem report sheet: reveals the lines of Dấu’s error log.")
                        }
                    }
                    if showsFaults {
                        ScrollView {
                            Text(verbatim: log)
                                .font(.system(.caption, design: .monospaced))
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(8)
                        }
                        .frame(maxHeight: Self.faultListMaxHeight)
                        .background(.quinary, in: RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
            if let crashes = diagnostics.crashText() {
                Toggle(isOn: $sendsCrashes) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Input Method Quit Unexpectedly")
                        Subtitle(Text(verbatim: crashes))
                    }
                }
                .toggleStyle(.checkbox)
            }
        } header: {
            Text("Dấu’s Errors on This Mac")
        } footer: {
            Subtitle(Text("The log has only Dấu’s event names and error codes, not what you type or the apps you use."))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func loadDiagnostics() async {
        #if DEBUG
        if DebugCapture.reportDirectory != nil {
            // Never the user's log or crash reports.
            diagnostics = DebugCapture.reportDiagnosticsSample ?? ReportDiagnostics()
            return
        }
        #endif
        diagnostics = await Task.detached(priority: .userInitiated) { ReportDiagnostics.read() }.value
    }

    /// The hint's second line, drawn as `EnableStep.logOutHint`.
    static func logOutHint(logOut: String) -> Text {
        Text("That app may still keep an old list of input sources. Log out (\(Image(systemName: "applelogo")) › \(logOut)) and log back in once, then try again; quitting and reopening the app isn’t enough. If it still happens, send a report below.")
    }

    /// The running apps, the one used right before Dấu chosen (`PreviousAppTracker`).
    private func loadApps() {
        #if DEBUG
        if DebugCapture.reportDirectory != nil {
            // Never the user's running apps.
            let sample = DebugCapture.reportSample
            choices = [sample.app]
            appID = sample.app.bundleID
            website = sample.website
            example = sample.example
            return
        }
        #endif
        let own = Bundle.main.bundleIdentifier
        let running = NSWorkspace.shared.runningApplications
            .filter { $0.activationPolicy == .regular }
            .compactMap { ReportedApp($0) }
        let previous = PreviousAppTracker.shared.previous
        choices = ReportedApp.choices(running: running, previous: previous, own: own)
        appID = previous?.bundleID ?? choices.first?.bundleID
    }

    private func open() {
        // The URL carries the report text: never logged.
        if !NSWorkspace.shared.open(report.issueURL()) {
            Logger.app.error("event=report-open-failed")
        }
        dismiss()
    }
}
