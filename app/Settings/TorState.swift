import Foundation
import SpectraCore

/// Live Tor bootstrap/connection state, as core's refresh engine reports it.
/// Drives the dashboard indicator and the settings status row.
///
/// Whether Tor runs follows core's committed settings; core applies them and
/// reports every status change through the refresh observer. This only asks
/// for a reconnect.
@MainActor
@Observable
final class TorState {
    private(set) var status: TorStatus = .stopped
    /// Core's reconnect, which answers with the status when it was asked.
    @ObservationIgnored private let requestReconnect: @MainActor () async throws -> TorStatus
    /// How many statuses the refresh observer has delivered.
    @ObservationIgnored private var adopted: UInt64 = 0

    init(reconnect: @escaping @MainActor () async throws -> TorStatus) {
        requestReconnect = reconnect
    }

    convenience init(bridge: WalletServiceBridge) {
        self.init(reconnect: { try await bridge.ready().reconnectTor() })
    }

    /// The refresh observer's writer.
    func adopt(_ status: TorStatus) {
        adopted &+= 1
        self.status = status
    }

    /// Ask core to reconnect. Its answer is the status when it was asked; one
    /// the refresh observer delivers meanwhile is newer and is kept.
    func reconnect() async {
        let asked = adopted
        let answer: TorStatus
        do { answer = try await requestReconnect() } catch { answer = .error(message: userErrorMessage(error)) }
        if adopted == asked { status = answer }
    }
}
