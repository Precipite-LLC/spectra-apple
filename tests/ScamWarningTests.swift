import Foundation
import SpectraCore
import SwiftUI
import Testing

@testable import Spectra

/// What the app says before a user pays an address made to look like another,
/// sends because someone told them to, or receives into an account other
/// people control, and what waits until they have read it.
@MainActor
@Suite(.isolatedAppState, .serialized)
struct ScamWarningTests: IsolatedAppStateSuite {
    /// Published test addresses, and one made to look like the first.
    private static let known = "0x70997970C51812dc3A010C7d01b50e0d17dc79C8"
    private static let lookalike = "0x7099f39Fd6e51aad88F6F4ce6aB8827279cf79C8"
    private static let contact = KnownAddress(address: known, holder: .contact(name: "Alex"))
    private static let ether = AssetHolding.fixture(name: "Ethereum", symbol: "ETH", chainId: .ethereum, amount: "1")

    private func show(_ view: some View, named name: String) async throws {
        let window = try RenderWindow()
        defer { window.close() }
        window.show(view.frame(width: RenderWindow.phoneSize.width, height: RenderWindow.phoneSize.height))
        try await Task.sleep(for: .milliseconds(300))
        window.layout()
        try window.record(named: name)
    }

    /// A form paying `address`, with core's answer about it in place.
    private func flow(paying address: String, _ check: RecipientCheck) -> SendFlowState {
        let flow = makeState().sendFlow
        flow.selectedHolding = { Self.ether }
        flow.address = address
        land(check, on: flow)
        return flow
    }

    private func land(_ check: RecipientCheck, on flow: SendFlowState) {
        flow.adoptPreviewResult(
            .success(OwnedSendPreview(
                walletId: "w", holdingKey: Self.ether.id, chainId: .ethereum, amount: "1",
                preview: SendPreview(
                    estimatedNetworkFee: "0.00042", spendableBalance: "1", maxSendable: "0.99958",
                    feeBasis: nil, estimatedTransactionBytes: nil, terms: .flat),
                networkFeeValue: nil, amountValue: nil, shortcuts: [:], recipient: check)),
            requestId: flow.previewRequestId, input: flow.previewInput)
    }

    private func check(
        new: Bool = true, lookalike: KnownAddress? = nil, large: LargeFirstPayment? = nil
    ) -> RecipientCheck {
        RecipientCheck(
            activity: nil, isOwnAddress: false, isNewToWallet: new, lookalike: lookalike, largeFirstPayment: large)
    }

    @Test func theGroupsThatDifferAreTheOnesMarked() {
        #expect(differingGroups(of: "0xAbCd1234", from: "0xabcd9234") == [1], "a hex address's case is no difference")
        #expect(differingGroups(of: "TAbcDefg", from: "TabcDefg") == [0], "a Base58 address's case is")
        #expect(differingGroups(of: "TAbcDefgHi", from: "TAbc") == [1, 2])
        #expect(differingGroups(of: Self.known, from: Self.known).isEmpty)
    }

    @Test func aLookalikeWaitsToBeComparedAndEachPairIsItsOwn() {
        let flow = flow(paying: Self.lookalike, check(lookalike: Self.contact))
        #expect(flow.lookalikeAwaitsComparison)
        #expect(
            !flow.destinationWarnings.contains(HighRiskSendWarning.newAddress.localizedText),
            "the card says more than that the address is new")
        flow.hasComparedLookalike = true
        #expect(!flow.lookalikeAwaitsComparison)

        let wallet = KnownAddress(address: Self.known, holder: .wallet(name: "Savings"))
        land(check(lookalike: wallet), on: flow)
        #expect(flow.lookalikeAwaitsComparison, "what was compared is not what is on screen")

        flow.useKnownAddress(wallet)
        #expect(flow.address == Self.known && flow.lookalike == nil, "the form pays the known address, unchecked yet")
        land(check(new: false), on: flow)
        #expect(!flow.lookalikeAwaitsComparison)
    }

    @Test func aLookalikeIsNamedInWordsWhereverAReviewListsIt() {
        for holder in [KnownAddressHolder.contact(name: "Alex"), .wallet(name: "Savings"), .paidBefore] {
            let known = KnownAddress(address: Self.known, holder: holder)
            let text = HighRiskSendWarning.lookalike(address: Self.lookalike, known: known).localizedText
            #expect(!text.contains("send.lookalike") && text.hasPrefix(known.lookalikeTitle))
            #expect(!known.holderText.hasPrefix("send.") && !known.useTitle.hasPrefix("send."))
        }
    }

    /// Asked of a first payment that takes much of the holding, and of any
    /// first payment made in front of someone else; never of a known payee.
    @Test func theQuestionIsAskedOfTheSendsAScamAsksFor() {
        let large = LargeFirstPayment(percent: 82, symbol: "ETH")
        #expect(flow(paying: Self.known, check(large: large)).asksAboutPressure(isScreenCaptured: false))
        #expect(flow(paying: Self.known, check()).asksAboutPressure(isScreenCaptured: true))
        #expect(!flow(paying: Self.known, check()).asksAboutPressure(isScreenCaptured: false))
        #expect(!flow(paying: Self.known, check(new: false)).asksAboutPressure(isScreenCaptured: true))
    }

    /// Covered only on core's word, until the user says the account is their
    /// own multisig, and asked again on the next visit.
    @Test func anAddressOthersControlIsCoveredUntilTheUserSaysItIsTheirs() async {
        struct Unreachable: Error {}
        let receive = makeState().receiveFlow
        receive.walletId = "w"
        receive.isPresented = true
        await receive.readControl { _ in throw Unreachable() }
        #expect(!receive.isAddressCovered, "a network that could not be read says nothing")
        await receive.readControl { _ in false }
        #expect(!receive.isAddressCovered)
        await receive.readControl { _ in true }
        #expect(receive.isAddressCovered)
        receive.isKnownMultisig = true
        #expect(!receive.isAddressCovered && receive.needsOtherKeys)
        receive.isPresented = false
        await receive.readControl { _ in true }
        #expect(receive.isAddressCovered)
        await receive.readControl { _ in
            receive.walletId = "another"
            return true
        }
        #expect(!receive.isAddressCovered, "an answer for the wallet it was asked of only")
    }

    @Test func theWarningsAreDrawn() async throws {
        try await show(
            ScrollView {
                VStack {
                    LookalikeWarning(destination: Self.lookalike, known: Self.contact, chain: .ethereum) {}
                    TickRow(text: AppLocalization.string("send.lookalike.confirm"), isOn: .constant(false))
                }.padding()
            }, named: "Lookalike")
        try await show(
            NavigationStack {
                SendPressurePage(largeFirstPayment: LargeFirstPayment(percent: 82, symbol: "ETH"), stop: {}, proceed: {})
            }, named: "Before you send")
    }

    /// A receive page whose account other people control, driven as the page
    /// drives it.
    @Test func aCoveredReceivePageIsDrawn() async throws {
        let state = makeState()
        let wallet = WalletState(name: "Main Wallet", chainId: .tron, address: "TJRabPrwbZy45sbavfcjinPJC18kjpRTv8",
            signing: .privateKey(passwordProtected: false))
        var cache = WalletDerivedCache.empty
        cache.walletById = [wallet.id: wallet]
        cache.receiveEnabledWallets = [wallet]
        cache.availableReceiveCoinsByWalletId = [
            wallet.id: [.fixture(name: "TRON", symbol: "TRX", chainId: .tron, amount: "1")]
        ]
        state.walletDerivedCache = cache
        state.beginReceive()
        let window = try RenderWindow()
        defer { window.close() }
        window.show(NavigationStack { ReceiveView(store: state) })
        // The page asks core, which knows no such wallet; its answer is put
        // in after that.
        try await Task.sleep(for: .milliseconds(400))
        state.receiveFlow.resolvedAddress = wallet.address ?? ""
        state.receiveFlow.error = nil
        await state.receiveFlow.readControl { _ in true }
        try await Task.sleep(for: .milliseconds(300))
        window.layout()
        try window.record(named: "Receive, covered")
        #expect(state.receiveFlow.isAddressCovered)
    }
}
