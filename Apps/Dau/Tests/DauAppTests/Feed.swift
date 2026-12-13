import AppKit
import SwiftUI
import Testing
import DauShared
@testable import Dau

/// Appcasts as `SUAppcast.items.map(\.channel)`.
enum Feed {
    /// Before the first stable release: betas only.
    static let betasOnly: [String?] = ["beta", "beta"]
    /// After it: the promoted last beta has lost its tag, a newer beta follows.
    static let withStable: [String?] = ["beta", nil, "beta"]
}
