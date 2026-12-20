import DauEngine
import Foundation
import Testing

@testable import DauInputMethodCore

@Suite("Calls back into the controller during a key or a reset (D18, KeyReentry)")
struct KeyReentryTests {
    @Test("idle: a call runs at once; busy: it runs after the body, in order, never nested")
    func deferral() {
        let r = KeyReentry()
        var order: [String] = []
        r.run { order.append("idle") }
        #expect(order == ["idle"] && !r.isBusy)
        r.run {
            order.append("outer")
            r.run {
                order.append("first")
                r.run { order.append("third") }  // kept by a kept call: after "second"
                order.append("first-end")
            }
            r.run { order.append("second") }
            #expect(r.key({ true }) == nil)  // a key inside: not handled
            order.append("outer-end")
        }
        #expect(order == ["idle", "outer", "outer-end", "first", "first-end", "second", "third"])
        #expect(!r.isBusy)
        #expect(r.key({ true }) == true)
    }

    /// `DauInputController`'s reentry pattern with the real composers and `KeyReentry`; the
    /// controller itself needs InputMethodKit, which this package does not link.
    final class Controller {
        var engine = VietEngine()
        var inPlace = InPlaceComposer()
        var composer = MarkedComposer()
        let reentry = KeyReentry()
        var underline = false
        var resets = 0

        func handle(_ route: KeyRoute, client: OddClient, time: TimeInterval) -> Bool {
            guard
                let consumed = reentry.key({
                    underline
                        ? composer.handle(route, engine: &engine, client: client).consumed
                        : inPlace.handle(route, time: time, engine: &engine, client: client)
                            .consumed
                })
            else {
                reentry.run { [self] in resetComposition(client: client) }
                return false
            }
            return consumed
        }

        /// `commitComposition`, `deactivateServer`.
        func commit(client: OddClient) {
            reentry.run { [self] in resetComposition(client: client) }
        }

        private func resetComposition(client: OddClient) {
            resets += 1
            inPlace.reset(engine: &engine)
            if composer.isComposing {
                _ = composer.commit(engine: &engine, client: client)  // insertText
            } else {
                composer.abandon(engine: &engine)
            }
        }
    }

    @Test("in-place: a client that commits from inside insertText; the reset runs after the key")
    func commitDuringInsert() {
        let controller = Controller()
        controller.inPlace.addMarksEnabled = false
        let client = OddClient(selection: NSRange(location: 0, length: 0))
        var calledBack = 0
        var time = 1.0
        for c in "to".unicodeScalars {
            time += 0.2
            _ = controller.handle(.character(c), client: client, time: time)
        }
        client.selection = NSRange(location: 2, length: 0)
        client.onInsert = {
            calledBack += 1
            controller.commit(client: client)
            #expect(controller.resets == 0)  // held back: the engine is borrowed
        }
        time += 0.2
        _ = controller.handle(.character("o"), client: client, time: time)  // "tô": one insertText
        #expect(calledBack == 1)
        #expect(controller.resets == 1)
        #expect(!controller.engine.isComposing)
        client.onInsert = nil
        controller.commit(client: client)  // idle: at once
        #expect(controller.resets == 2)
    }

    @Test(
        "underline: a reset commits the word, and the client commits and deactivates from inside that insertText"
    )
    func commitDuringResetCommit() {
        let controller = Controller()
        controller.underline = true
        let client = OddClient(selection: NSRange(location: NSNotFound, length: NSNotFound))
        for c in "vieet".unicodeScalars {
            _ = controller.handle(.character(c), client: client, time: 1.0)
        }
        #expect(controller.composer.isComposing)
        var calledBack = 0
        client.onInsert = {
            calledBack += 1
            controller.commit(client: client)  // commitComposition
            controller.commit(client: client)  // deactivateServer
            #expect(controller.resets == 1)  // only the reset that is committing
        }
        controller.commit(client: client)  // e.g. a click: commits "viêt" with insertText
        #expect(calledBack == 1)  // the nested resets had nothing left to commit
        #expect(controller.resets == 3)
        #expect(client.inserts.map(\.0) == ["viêt"])
        #expect(!controller.composer.isComposing && !controller.engine.isComposing)
        #expect(!controller.reentry.isBusy)
    }

    @Test("underline: a key typed by the client while a reset commits is not handled")
    func keyDuringResetCommit() {
        let controller = Controller()
        controller.underline = true
        let client = OddClient(selection: NSRange(location: NSNotFound, length: NSNotFound))
        for c in "ddi".unicodeScalars {
            _ = controller.handle(.character(c), client: client, time: 1.0)
        }
        var nested: Bool?
        client.onInsert = {
            client.onInsert = nil
            nested = controller.handle(.character("a"), client: client, time: 1.1)
        }
        controller.commit(client: client)
        #expect(nested == false)
        #expect(client.inserts.map(\.0) == ["đi"])
        #expect(controller.resets == 2)  // the commit, then the reset kept for the nested key
    }
}
