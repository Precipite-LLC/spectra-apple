import Foundation
import SpectraCore
import SwiftUI
import Testing

@testable import Spectra

@MainActor
@Suite(.isolatedAppState, .serialized)
struct MultisigSignersTests: IsolatedAppStateSuite {
    private let owners = [
        "0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266",
        "0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC",
        "0x90F79bf6EB2c4f870365E785982E1f101E93b906",
    ]
    private let joining = "0x15d34AAf54267DB7D7c367839AAf71A00a2C6A65"

    private func safe() -> WalletState {
        WalletState(
            name: "Safe", chainId: .ethereum, address: "0x70997970C51812dc3A010C7d01b50e0d17dc79C8", signing: .watchOnly)
    }

    private func show(_ view: some View, named name: String) throws {
        let window = try RenderWindow()
        defer { window.close() }
        window.show(
            NavigationStack { view }.frame(width: RenderWindow.phoneSize.width, height: RenderWindow.phoneSize.height))
        window.layout()
        try window.record(named: name)
    }

    @Test func theEditorShowsTheSetToChange() throws {
        try show(
            MultisigSignersView(
                store: makeState(), wallet: safe(),
                rules: MultisigSignerRules(maxSigners: 50, maxWeight: 1, hasHighThreshold: false, removable: false),
                current: MultisigSignerChange(
                    permission: nil, signers: owners.map { MultisigSignerWeight(signer: $0, weight: 1) }, threshold: 2,
                    highThreshold: nil, expiresInSecs: nil)
            ) { _ in },
            named: "Change signers of a Safe")
    }

    @Test func aWeightedEditorTakesWeightsAndTwoThresholds() throws {
        let wallet = WalletState(
            name: "Treasury", chainId: .stellar, address: "GBRPYHIL2CI3FNQ4BXLFMNDLFJUNPU2HY3ZMFSHONUCEOASW7QC7OX2H",
            signing: .watchOnly)
        try show(
            MultisigSignersView(
                store: makeState(), wallet: wallet,
                rules: MultisigSignerRules(maxSigners: 21, maxWeight: 255, hasHighThreshold: true, removable: false),
                current: MultisigSignerChange(
                    permission: nil,
                    signers: [
                        MultisigSignerWeight(signer: wallet.address!, weight: 1),
                        MultisigSignerWeight(
                            signer: "GDW6AUTBXTOC7FIKUO5BOO3OGLK4SF7ZPOBLMQHMZDI45J2Z6VXRB5NR", weight: 2),
                    ], threshold: 2, highThreshold: 3, expiresInSecs: nil)
            ) { _ in },
            named: "Change signers by weight")
    }

    @Test func aChangeShowsEverySignerAndWhatItCosts() throws {
        let change = MultisigPolicyChange(
            permissions: [
                MultisigPermissionChange(
                    name: "Safe 1.4.1", thresholdBefore: 2, threshold: 3,
                    signers: [
                        MultisigSignerWeightChange(signer: owners[0], weightBefore: 1, weight: 1, walletId: nil),
                        MultisigSignerWeightChange(signer: owners[1], weightBefore: 1, weight: 1, walletId: nil),
                        MultisigSignerWeightChange(signer: owners[2], weightBefore: 1, weight: 0, walletId: nil),
                        MultisigSignerWeightChange(signer: joining, weightBefore: 0, weight: 1, walletId: nil),
                    ])
            ],
            warnings: [
                LocalizableMessage(
                    template: "%@: every signer's key is needed. Losing any one of them locks this permission for good.",
                    args: ["Safe 1.4.1"])
            ])
        let session = MultisigSession(
            id: "session", walletId: "safe", chain: .ethereum, scheme: .safe, createdAt: 0, problem: nil, notice: nil,
            takesSignatures: true, transactionId: "0x01", reviewDigest: "0x01", threshold: 2, signers: [],
            signedWeight: 0, inputs: [], outputs: [], change: change, fee: "0", warnings: [], deposit: nil,
            attached: nil, sequence: "0", expiresAt: nil, expiresAtHeight: nil, complete: false, cancellerWalletId: nil,
            data: "{}", submittedTxid: nil)
        try show(
            SpectraList { MultisigChangeSections(store: makeState(), session: session, change: change) },
            named: "A change of signers")
    }
}
