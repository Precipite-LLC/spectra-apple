import Foundation
import SpectraCore
import SwiftUI
import Testing

@testable import Spectra

@MainActor
@Suite(.isolatedAppState, .serialized)
struct SafeExecutionTests: IsolatedAppStateSuite {
    /// The execution of a Safe's session is a send of the owner's: it is built
    /// for that owner's wallet, never for the Safe's.
    @Test func anExecutedSessionGoesToTheExecutorsWallet() async throws {
        let safe = "0x70997970C51812dc3A010C7d01b50e0d17dc79C8"
        let executor = WalletState(
            name: "Owner", chainId: .ethereum, address: "0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266",
            signing: .seedPhrase(passwordProtected: true))
        let session = MultisigSession(
            id: "session", walletId: "safe-wallet", chain: .ethereum, scheme: .safe, createdAt: 0, problem: nil,
            notice: nil, takesSignatures: true, transactionId: "0x01", reviewDigest: "0x01", threshold: 1,
            signers: [], signedWeight: 1, inputs: [],
            outputs: [MultisigOutput(
                address: "0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC", value: "1", isChange: false, data: nil,
                asset: nil, memo: nil, symbol: "ETH", decimals: 18, amount: "0.000000000000000001",
                isAllowance: false, unlimited: false, expiresAt: nil, warnings: [])],
            change: nil, fee: "0", warnings: [], deposit: nil, attached: nil, sequence: "0", expiresAt: nil, expiresAtHeight: nil,
            complete: true, cancellerWalletId: nil, data: "{}", submittedTxid: nil)
        var built: [[String]] = []
        let view = NavigationStack {
            SafeExecutionView(store: makeState(), safe: safe, session: session, executor: executor) {
                built.append([$0, $1])
                throw DisplayedError("not built")
            }
        }
        let window = try RenderWindow()
        defer { window.close() }
        window.show(view.frame(width: RenderWindow.phoneSize.width, height: RenderWindow.phoneSize.height))
        for _ in 0..<200 where built.isEmpty { try await Task.sleep(for: .milliseconds(10)) }
        window.layout()
        try window.record(named: "Safe execution")
        #expect(built == [["session", executor.id]])
    }
}
