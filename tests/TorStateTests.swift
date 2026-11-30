import Foundation
import SpectraCore
import Testing
@testable import Spectra

@MainActor
@Suite(.timeLimit(.minutes(1)))
struct TorStateTests {
    /// A reconnect answers with the status when it was asked; one the refresh
    /// observer delivers before that answer lands is newer and stays.
    @Test func aStatusTheObserverDeliversDuringAReconnectStays() async {
        let gate = SuspensionGate<TorStatus>()
        let tor = TorState(reconnect: { await gate.wait() })
        let reconnect = Task { await tor.reconnect() }
        await gate.reached()
        tor.adopt(.ready)
        gate.resume(.bootstrapping(percent: 0))
        await reconnect.value
        #expect(tor.status == .ready)
    }

    @Test func aReconnectsAnswerShowsWhenNothingNewerArrived() async {
        let tor = TorState(reconnect: { .bootstrapping(percent: 10) })
        await tor.reconnect()
        #expect(tor.status == .bootstrapping(percent: 10))
    }
}
