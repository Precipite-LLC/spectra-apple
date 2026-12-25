import SpectraCore
import Testing
@testable import Spectra

@MainActor
@Suite(.isolatedAppState)
struct SendPaymentMemoTests: IsolatedAppStateSuite {
    /// The composer offers the kinds core names for each network, sends a
    /// memo only once something is typed, and forgets it on another holding.
    @Test func memoFollowsCoreKindsAndTheSelectedHolding() {
        #expect(paymentMemoKinds(chain: .xrp) == [.destinationTag])
        #expect(paymentMemoKinds(chain: .stellar) == [.memoText, .memoId])
        #expect(paymentMemoKinds(chain: .ton) == [.comment])
        #expect(paymentMemoKinds(chain: .ethereum).isEmpty)

        let flow = makeState().sendFlow
        flow.holdingKey = "xrp:native"
        flow.memoKind = .destinationTag
        #expect(flow.paymentMemo == nil)
        flow.memoText = "0"
        #expect(flow.paymentMemo == PaymentMemo(kind: .destinationTag, value: "0"))

        flow.holdingKey = "stellar:native"
        #expect(flow.memoKind == nil && flow.memoText.isEmpty && flow.paymentMemo == nil)

        flow.memoKind = .memoId
        flow.memoText = "1029384756"
        flow.close()
        #expect(flow.paymentMemo == nil, "Closing the composer clears the memo with the rest of the form")
    }

    /// A code that fixes its memo locks it for the recipient the code named,
    /// whichever wallet pays: another address lets go of the code, and of the
    /// expiry that came with it. An answer that lands after the holding
    /// changed fills in nothing.
    @Test func aScannedCodeHoldsOnlyForItsRecipient() async throws {
        let code = "algorand://GD64YIY3TWGDMCNPP553DZPPR6LDUSFQOIJVFDPPXWEG3FVOJCCDBBHU5A?xnote=order%2042#arc26"
        let algorand = AssetHolding.fixture(name: "Algorand", symbol: "ALGO", chainId: .algorand, amount: "1")
        let ether = AssetHolding.fixture(name: "Ethereum", symbol: "ETH", chainId: .ethereum, amount: "1")
        let flow = makeState().sendFlow
        flow.selectedHolding = { algorand }
        flow.isPresented = true
        defer { flow.close() }

        flow.address = try await flow.applyScannedPayment(code)
        #expect(flow.paymentMemo?.value == "order 42")
        #expect(flow.scannedPayment?.memoLocked == true, "Writing the address it returned keeps the code")

        flow.walletId = "another wallet"
        #expect(flow.scannedPayment?.memoLocked == true)

        flow.address = ""
        #expect(flow.scannedPayment == nil)

        // The holding the code is read for, then the one chosen meanwhile.
        var selected = algorand
        flow.selectedHolding = {
            defer { selected = ether }
            return selected
        }
        await #expect(throws: CancellationError.self) { try await flow.applyScannedPayment(code) }
        #expect(flow.address.isEmpty && flow.scannedPayment == nil)
    }
}
