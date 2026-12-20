import AppKit
import DauShared
import SwiftUI
import Testing

@testable import Dau

@MainActor
final class FakeChannelStore: ReleaseChannelStore {
    var channel: ReleaseChannel?
    var stableReleaseExists: Bool?
    init(channel: ReleaseChannel? = nil, stableReleaseExists: Bool? = nil) {
        self.channel = channel
        self.stableReleaseExists = stableReleaseExists
    }
}
