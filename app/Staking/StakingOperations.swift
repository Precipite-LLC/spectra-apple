import Foundation
import SpectraCore

/// The screen calls these operations on core. Tests can suspend an individual
/// operation to exercise cancellation without opening a network connection.
@MainActor
struct StakingOperations {
    /// What an action delegates to: validators or pools, or for a vote, DReps.
    var validators: @MainActor (Chain, StakingAction) async throws -> [StakingValidator]
    var positions: @MainActor (String, Chain, [String], String?) async throws -> [StakingPosition]
    var saved: @MainActor () async throws -> [SendArtifact]
    var build: @MainActor (StakingRequest, String?) async throws -> SendArtifact
    /// The nodes a staged artifact can go to, by its id.
    var endpoints: @MainActor (String) async throws -> [String]
    /// The artifact, its review digest, its wallet's password and, for a
    /// stake another network registers, the registering wallet's.
    var sign: @MainActor (String, String, String?, String?) async throws -> SendArtifact
    var broadcast: @MainActor (String, [String]) async throws -> SendArtifact
    var inspect: @MainActor (String) async throws -> SendArtifact
    /// Core's answer for a staged artifact, read by its id.
    var progress: @MainActor (SendArtifact) async throws -> SendProgress
    var recheck: @MainActor (String, String?) async throws -> SendArtifact
    var repair: @MainActor (String, String?) async throws -> SendArtifact
    var discard: @MainActor (String) async throws -> Void

    static func live(bridge: WalletServiceBridge) -> Self {
        Self(
            validators: { try await bridge.ready().fetchStakingValidators(chainId: $0, action: $1) },
            positions: {
                try await bridge.ready().fetchStakingPositions(walletId: $0, chainId: $1, targets: $2, password: $3)
            },
            saved: { try await bridge.ready().storedSends().sends.map(\.artifact) },
            build: { try await bridge.ready().buildStaking(request: $0, password: $1) },
            endpoints: { try await bridge.ready().sendEndpoints(id: $0) },
            sign: {
                try await bridge.ready().signSend(
                    id: $0, reviewDigest: $1, password: $2, registrationPassword: $3)
            },
            broadcast: { try await bridge.ready().broadcastSend(id: $0, endpoints: $1) },
            inspect: { try await bridge.ready().inspectSend(id: $0) },
            progress: { try await bridge.ready().sendProgress(id: $0.id) },
            recheck: { try await bridge.ready().recheckStaking(id: $0, password: $1) },
            repair: { try await bridge.ready().repairStaking(id: $0, password: $1) },
            discard: { try await bridge.ready().discardSend(id: $0) }
        )
    }
}
