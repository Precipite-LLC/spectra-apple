import Foundation
import SpectraCore
import SwiftUI
import Testing

@testable import Spectra

@MainActor
@Suite(.isolatedAppState, .serialized)
struct MultisigCancellationTests: IsolatedAppStateSuite {
    /// The cancellation of a Substrate multisig's transfer is built from its
    /// session as the sheet opens, and its review is of the wallet that
    /// signs it.
    @Test func aCancellationIsBuiltFromItsSession() async throws {
        let account = "14E5nqKAp3oAJcmzgZhUD2RcptBeUBScxKHgJKU4HPNcKVf3"
        let signatory = "15oF4uVJwmo4TdGW7VfQxNLavjCXviqxT9S1MgbjMNHr6Sp5"
        let canceller = WalletState(
            name: "Alice", chainId: .polkadot, address: signatory, signing: .seedPhrase(passwordProtected: false))
        let session = MultisigSession(
            id: "session", walletId: "vault", chain: .polkadot, scheme: .substrateMultisig, createdAt: 0, problem: nil,
            notice: nil, takesSignatures: true, transactionId: "0x01", reviewDigest: "0x01", threshold: 2,
            signers: [], signedWeight: 1, inputs: [],
            outputs: [MultisigOutput(
                address: account, value: "15000000000", isChange: false, data: nil, asset: nil, memo: nil, symbol: "DOT",
                decimals: 10, amount: "1.5", isAllowance: false, unlimited: false, expiresAt: nil, warnings: [])],
            change: nil, fee: "0", warnings: [], deposit: nil, attached: nil, sequence: "201-1", expiresAt: nil,
            expiresAtHeight: nil, complete: false, cancellerWalletId: canceller.id, data: "0x", submittedTxid: nil)
        let artifact = SendArtifact(
            id: "cancellation", revision: 0, stage: .prepared, walletId: canceller.id, chainId: .polkadot,
            sender: signatory, recipient: signatory, memo: nil, amount: "0.20152",
            additionalPayments: [], asset: "DOT", symbol: "DOT", staking: nil,
            operation: .cancelMultisig(
                sessionId: session.id, account: account, transaction: session.transactionId, timepoint: "201-1",
                deposit: "0.20152"),
            createdAt: 0, reviewDigest: "digest",
            review: SendArtifactReview(
                warnings: [], staking: nil, transferTerms: nil,
                networkFee: NetworkFee(amount: "0.0021", bound: .estimate, value: nil)),
            preparedFields: [], signingPayloadHex: "", signedPayload: nil, transactionHash: nil, attempts: [],
            selectedEndpoints: [])
        var built: [String] = []
        let view = NavigationStack {
            MultisigCancellationView(store: makeState(), session: session, canceller: canceller) {
                built.append($0)
                return artifact
            }
        }
        let window = try RenderWindow()
        defer { window.close() }
        window.show(view.frame(width: RenderWindow.phoneSize.width, height: RenderWindow.phoneSize.height))
        for _ in 0..<200 where built.isEmpty { try await Task.sleep(for: .milliseconds(10)) }
        try await Task.sleep(for: .milliseconds(50))
        window.layout()
        try window.record(named: "Multisig cancellation")
        #expect(built == ["session"])
    }
}
