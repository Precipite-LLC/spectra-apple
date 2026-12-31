import Foundation
import Observation
import SpectraCore
import os
import Testing
@testable import Spectra

@MainActor
@Suite(.isolatedAppState)
struct SendPreviewAdoptionTests: IsolatedAppStateSuite {

    @Test func quoteCannotBeReusedForAnotherWalletHoldingOrNetwork() {
        let store = SendPreviewStore()
        let preview = SendPreview(
            estimatedNetworkFee: "0.000005", spendableBalance: "1", maxSendable: "0.999995",
            feeBasis: nil, estimatedTransactionBytes: nil, terms: .flat)
        let quote = OwnedSendPreview(walletId: "w", holdingKey: "solana:native", chainId: Chain.solana, amount: "1",
            preview: preview, networkFeeValue: nil, amountValue: nil,
            shortcuts: [100: "0.999994999"], recipient: nil)
        store.apply(quote)
        let sol = AssetHolding.fixture(name: "Solana", symbol: "SOL", chainId: Chain.solana, amount: "1")
        #expect(store.quote(walletId: "w", coin: sol)?.shortcuts[100] == "0.999994999")
        #expect(store.quote(walletId: "other", coin: sol) == nil)
        let token = AssetHolding.fixture(name: "Other", symbol: "OTH", chainId: Chain.solana, tokenStandard: .spl,
            contractAddress: "other", amount: "1")
        #expect(store.quote(walletId: "w", coin: token) == nil)
        // The same asset on another network is another holding.
        let devnet = AssetHolding.fixture(name: "Solana", symbol: "SOL", chainId: Chain.solanaDevnet, amount: "1")
        #expect(store.quote(walletId: "w", coin: devnet) == nil)
        store.reset()
        #expect(store.quote(walletId: "w", coin: sol) == nil)
    }

    /// An override turned on starts from what the network asks, so it is an
    /// edit of the quote rather than an empty field that is an error at once.
    @Test func overridesStartFromTheQuoteAndKeepWhatWasTyped() {
        let flow = makeState().sendFlow
        flow.useCustomEvmFees = true
        #expect(flow.customEvmMaxFeeGwei.isEmpty, "no quote, nothing to start from")
        flow.useCustomEvmFees = false
        flow.previewStore.apply(OwnedSendPreview(
            walletId: "w", holdingKey: "ethereum:native", chainId: .ethereum, amount: "1",
            preview: SendPreview(
                estimatedNetworkFee: "0.00042", spendableBalance: "1", maxSendable: "0.99958",
                feeBasis: nil, estimatedTransactionBytes: nil,
                terms: .evm(terms: EvmFeeTerms(
                    nonce: 7, gasLimit: 21_000, maxFeePerGasGwei: "20", maxPriorityFeePerGasGwei: "1.5"))),
            networkFeeValue: nil, amountValue: nil, shortcuts: [:],
            recipient: nil))
        flow.useCustomEvmFees = true
        flow.evmManualNonceEnabled = true
        #expect(flow.customEvmMaxFeeGwei == AmountPresentation.decimalFieldText("20"))
        #expect(flow.customEvmPriorityFeeGwei == AmountPresentation.decimalFieldText("1.5"))
        #expect(flow.evmManualNonce == "7")
        #expect(flow.customEvmFeeValidationError == nil)
        #expect(flow.evmNonceValidationError == nil)
        flow.evmManualNonce = "9"
        flow.evmManualNonceEnabled = false
        flow.evmManualNonceEnabled = true
        #expect(flow.evmManualNonce == "9", "a typed value is not replaced")
    }

    /// An override that does not parse asks core for nothing, with a holding
    /// chosen and the rest of the form complete: the field says what is
    /// wrong, and the last quote stays as the network's terms.
    @Test func anUnparsedOverrideAsksForNoQuote() async {
        let flow = makeState().sendFlow
        let ether = AssetHolding.fixture(name: "Ethereum", symbol: "ETH", chainId: .ethereum, amount: "1")
        flow.selectedHolding = { ether }
        flow.address = "0x70997970C51812dc3A010C7d01b50e0d17dc79C8"
        flow.amount = "1"
        flow.evmManualNonceEnabled = true
        flow.evmManualNonce = "not a number"
        await flow.refreshPreview()
        #expect(flow.previewError == nil)
        #expect(!flow.isPreparingPreview)
    }

    @Test func previewDiscardsStaleSuccessAndFailureForEveryFormEdit() {
        let store = makeState()
        let edits: [(AppState) -> Void] = [
            { $0.sendFlow.walletId = "other" }, { $0.sendFlow.holdingKey = "other" },
            { $0.sendFlow.amount = "2" }, { $0.sendFlow.address = "other" },
            { $0.sendFlow.evmManualNonceEnabled.toggle() }, { $0.sendFlow.evmManualNonce = "invalid" },
            { $0.sendFlow.useCustomEvmFees.toggle() }, { $0.sendFlow.customEvmMaxFeeGwei = "invalid" },
            { $0.sendFlow.customEvmPriorityFeeGwei = "invalid" },
            { $0.sendFlow.memoKind = .memoText; $0.sendFlow.memoText = "other" },
            { $0.sendFlow.previewRequestId = UUID() },
        ]
        for edit in edits {
            let input = store.sendFlow.previewInput
            let request = store.sendFlow.previewRequestId
            edit(store)
            store.sendFlow.previewError = "current quote failure"
            store.sendFlow.adoptPreviewResult(.failure(NSError(domain: "old", code: 1)),
                requestId: request, input: input)
            #expect(store.sendFlow.previewError == "current quote failure")
            store.sendFlow.adoptPreviewResult(.success(nil), requestId: request, input: input)
            #expect(store.sendFlow.previewError == "current quote failure")
            #expect(!store.sendFlow.quoteIsCurrent)
        }
        // A quote's failure is the quote's, not the build's or the broadcast's.
        store.sendFlow.session.error = "current build failure"
        store.sendFlow.adoptPreviewResult(.failure(NSError(domain: "current", code: 1,
            userInfo: [NSLocalizedDescriptionKey: "current failure"])),
            requestId: store.sendFlow.previewRequestId, input: store.sendFlow.previewInput)
        #expect(store.sendFlow.previewError == "current failure")
        #expect(store.sendFlow.session.error == "current build failure")
        let oldRequest = store.sendFlow.previewRequestId
        store.cancelSend()
        #expect(store.sendFlow.previewRequestId != oldRequest)
    }

    /// A quote is current for the form it answered, and stops being so at
    /// the first edit: nothing builds from a quote for another form.
    @Test func aQuoteIsCurrentOnlyForTheFormItAnswered() {
        let flow = makeState().sendFlow
        flow.walletId = "w"
        flow.holdingKey = "ethereum:native"
        flow.address = "0x70997970C51812dc3A010C7d01b50e0d17dc79C8"
        flow.amount = "1"
        #expect(!flow.quoteIsCurrent)
        flow.adoptPreviewResult(.success(nil), requestId: flow.previewRequestId, input: flow.previewInput)
        #expect(flow.quoteIsCurrent)
        flow.amount = "2"
        #expect(!flow.quoteIsCurrent)
    }

    /// A composer off screen asks for nothing: with a holding chosen, typing
    /// starts neither the recipient check nor the quote, even once the pause
    /// a presented composer waits for has passed.
    @Test func aComposerOffScreenSchedulesNoRequests() async throws {
        let flow = makeState().sendFlow
        let ether = AssetHolding.fixture(name: "Ethereum", symbol: "ETH", chainId: .ethereum, amount: "1")
        flow.selectedHolding = { ether }
        flow.address = "0x70997970C51812dc3A010C7d01b50e0d17dc79C8"
        flow.amount = "1"
        try await Task.sleep(for: .milliseconds(700))
        #expect(!flow.isResolvingRecipient && flow.currentRecipient == nil && flow.recipientProblem == nil)
        #expect(!flow.isPreparingPreview && flow.previewError == nil)
    }

    /// A view that read the recipient before core answered is told when the
    /// answer lands: the composer's Next button reads nothing else that
    /// changes, and stayed disabled beside a valid address.
    @Test func aResolvedRecipientReachesAViewThatReadItUnresolved() async throws {
        let flow = makeState().sendFlow
        let ether = AssetHolding.fixture(name: "Ethereum", symbol: "ETH", chainId: .ethereum, amount: "1")
        flow.selectedHolding = { ether }
        flow.isPresented = true
        defer { flow.close() }
        flow.address = "0x70997970C51812dc3A010C7d01b50e0d17dc79C8"
        let told = ChangeFlag()
        let unresolved = withObservationTracking { flow.currentRecipient } onChange: { told.set() }
        #expect(unresolved == nil)
        // By turns, not by the clock: the suites share the main actor, and the
        // wait for it alone can outlast any deadline.
        for _ in 0..<100 where flow.currentRecipient == nil {
            try await Task.sleep(for: .milliseconds(50))
        }
        #expect(flow.currentRecipient != nil)
        #expect(told.isSet)
    }
}

/// Set from an observation's change handler, which may run on any thread.
private final class ChangeFlag: Sendable {
    private let value = OSAllocatedUnfairLock(initialState: false)
    func set() { value.withLock { $0 = true } }
    var isSet: Bool { value.withLock { $0 } }
}
