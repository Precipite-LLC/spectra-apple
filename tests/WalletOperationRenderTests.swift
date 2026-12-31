import Foundation
import SpectraCore
import SwiftUI
import Testing

@testable import Spectra

/// The pages that send BRC-20 tokens in two steps and deploy a Safe draw
/// from what core gives them, and build nothing until asked to.
@MainActor
@Suite(.isolatedAppState, .serialized)
struct WalletOperationRenderTests: IsolatedAppStateSuite {
    private static let taproot = "bc1p5d7rjq7g6rdk2yhzks9smlaqtedr4dekq08ge8ztwac72sfr9rusxg3297"
    private static let reveal = "8d0f4e3c1a2b3c4d5e6f708192a3b4c5d6e7f8091a2b3c4d5e6f708192a3b4c5"

    private func show(_ view: some View, named name: String) async throws {
        let window = try RenderWindow()
        defer { window.close() }
        window.show(
            NavigationStack { view }.frame(width: RenderWindow.phoneSize.width, height: RenderWindow.phoneSize.height))
        try await Task.sleep(for: .milliseconds(300))
        window.layout()
        try window.record(named: name)
    }

    private func wallet(_ chain: Chain, _ address: String) -> WalletState {
        WalletState(name: "Main", chainId: chain, address: address, signing: .seedPhrase(passwordProtected: false))
    }

    @Test func everyStateOfAnInscribedTransferSaysWhatCanBeDone() async throws {
        let wallet = wallet(.bitcoin, Self.taproot)
        let transfers = [
            Brc20TransferState.ready, .waitingForConfirmation, .revealMissing, .notCounted,
        ].enumerated().map { index, state in
            Brc20TransferInscription(
                inscription: "\(Self.reveal)i\(index)", ticker: "ordi", amount: "12.5", address: Self.taproot,
                state: state, revealTxid: Self.reveal, commitTxid: Self.reveal, transactionId: "stored")
        }
        try await show(
            SpectraList {
                Brc20TransferSection(
                    wallet: wallet,
                    transfers: Brc20Transfers(chain: .bitcoin, transfers: transfers, complete: false),
                    move: { _ in }, submitAgain: { _ in })
            },
            named: "BRC-20 transfers")
    }

    @Test func inscribingShowsTheTextAndBothFees() async throws {
        try await show(
            Form {
                Brc20InscriptionSummary(
                    chain: .bitcoin,
                    operation: .inscribeBrc20Transfer(
                        ticker: "ordi", amount: "12.5",
                        content: #"{"p":"brc-20","op":"transfer","tick":"ordi","amt":"12.5"}"#,
                        inscription: "\(Self.reveal)i0", commitTxid: Self.reveal, postage: "0.00000546",
                        commitFee: "0.0000154", revealFee: "0.0000146"))
            },
            named: "BRC-20 inscription")
    }

    @Test func takingAPaymentBackSaysWhatReturnsAndWhatItWasFor() async throws {
        try await show(
            Form {
                Brc20CommitReturnSummary(
                    chain: .bitcoin,
                    operation: .returnBrc20Commit(ticker: "ordi", amount: "12.5", address: Self.taproot),
                    returned: "0.00000628")
            },
            named: "BRC-20 payment taken back")
        try await show(
            TakeBackBrc20View(store: makeState(), wallet: wallet(.bitcoin, Self.taproot)),
            named: "Take back a first payment")
    }

    @Test func aSafeBeginsWithTheWalletAsItsOwner() async throws {
        try await show(
            WalletDeploySafeView(
                store: makeState(), wallet: wallet(.ethereum, "0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266")),
            named: "New Safe")
    }

    @Test func aDeploymentShowsTheSafeAndItsOwners() async throws {
        try await show(
            Form {
                SafeDeploymentSections(
                    store: makeState(), chain: .ethereum, safe: "0x70997970C51812dc3A010C7d01b50e0d17dc79C8",
                    owners: ["0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266", "0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC"],
                    threshold: 2, version: "1.4.1")
            },
            named: "Safe deployment")
    }
}
