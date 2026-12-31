import Foundation

/// Transient native flow state; persisted domain data remains in core.
@MainActor
@Observable
final class ReceiveFlowState {
    var walletId: String = ""
    /// The wallet was chosen before the flow opened, so the flow opens on its
    /// address rather than on the list, and Back leaves the flow.
    var opensOnAddress = false
    var holdingKey: String = ""
    var resolvedAddress: String = ""
    var error: String?
    @ObservationIgnored var requestId = UUID() // Reject stale asynchronous results.
    var isResolving: Bool = false
    /// Core's answer that this wallet's key alone cannot move the account's
    /// funds. `false` until it answers, and where it could not ask.
    private(set) var needsOtherKeys = false
    /// The user said the account is their own multisig, so its address is
    /// shown. Said again on each visit.
    var isKnownMultisig = false
    /// The address stays covered, uncopied and unshared.
    var isAddressCovered: Bool { needsOtherKeys && !isKnownMultisig }
    /// The page the flow was pushed over, by its id; `nil` for Home itself.
    var presentingPage: String?
    var isPresented: Bool = false {
        didSet {
            guard oldValue && !isPresented else { return }
            clearAddress()
            clearControl()
        }
    }

    func clearControl() {
        needsOtherKeys = false
        isKnownMultisig = false
    }

    /// Ask who controls the chosen wallet's account. A network that could not
    /// be read says nothing about it.
    func readControl(_ needsOtherKeys: (_ walletId: String) async throws -> Bool) async {
        clearControl()
        guard !walletId.isEmpty else { return }
        let asked = walletId
        let answer = (try? await needsOtherKeys(asked)) ?? false
        guard !Task.isCancelled, walletId == asked else { return }
        self.needsOtherKeys = answer
    }

    func clearAddress() {
        requestId = UUID()
        resolvedAddress = ""
        error = nil
        isResolving = false
    }

    func reset() {
        clearAddress()
        clearControl()
        walletId = ""
        opensOnAddress = false
        holdingKey = ""
        isPresented = false
    }
}
