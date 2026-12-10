import SpectraCore
import Testing
@testable import Spectra

/// A send's options as the composer hands them to core: a Bitcoin send's
/// fee rate, chosen coins and further recipients, a Monero send's fee
/// priority and further recipients, and the coins it offers to choose.
/// Core judges each value when it builds; these guard what the app sends it.
@MainActor
@Suite(.isolatedAppState)
struct SendOptionsTests: IsolatedAppStateSuite {
    private let bitcoin = AssetHolding.fixture(name: "Bitcoin", symbol: "BTC", chainId: .bitcoin, amount: "1")
    private let monero = AssetHolding.fixture(name: "Monero", symbol: "XMR", chainId: .monero, amount: "1")

    /// Only a send of a network's own coin sends options, and only those
    /// core says its network offers; every other send sends none.
    @Test func optionsGoOnlyWhereCoreOffersThem() {
        #expect(SendFlowState.optionsOffered(bitcoin) == SendOptionsOffered(
            feeRate: true, feePriority: false, coins: true, furtherRecipients: true))
        #expect(SendFlowState.optionsOffered(monero) == SendOptionsOffered(
            feeRate: false, feePriority: true, coins: false, furtherRecipients: true))
        #expect(offersChildPaysForParent(chain: .bitcoin))
        #expect(!offersChildPaysForParent(chain: .monero))

        let flow = makeState().sendFlow
        #expect(flow.sendOptions(for: bitcoin) == SendOptions(
            feeRate: nil, feePriority: nil, coins: [], additionalPayments: []))
        #expect(flow.sendOptions(for: nil) == nil)
        for chain in [Chain.ethereum, .litecoin] {
            #expect(flow.sendOptions(for: .fixture(name: "Coin", symbol: "C", chainId: chain, amount: "1")) == nil)
        }
        let token = AssetHolding.fixture(
            name: "Token", symbol: "TKN", chainId: .bitcoin, tokenStandard: .erc20, contractAddress: "token", amount: "1")
        #expect(!token.isNativeCoin)
        #expect(flow.sendOptions(for: token) == nil)
    }

    /// An empty rate is the network's; what is typed goes to core as typed,
    /// trimmed. A recipient row left blank is dropped, and a half-typed one
    /// goes for core to judge.
    @Test func optionsCarryWhatWasTypedInOrder() {
        let flow = makeState().sendFlow
        flow.utxoFeeRate = " 12.5 "
        flow.utxoCoins = [CoinOutpoint(txid: "aa", vout: 1), CoinOutpoint(txid: "bb", vout: 0)]
        flow.furtherRecipients = [
            SendPaymentDraft(address: " bc1qfirst ", amount: "0.1"), SendPaymentDraft(address: " ", amount: ""),
            SendPaymentDraft(address: "bc1qsecond", amount: ""),
        ]
        flow.feePriority = .fastest
        let options = flow.sendOptions(for: bitcoin)
        #expect(options?.feeRate == "12.5")
        #expect(options?.feePriority == nil)
        #expect(options?.coins == flow.utxoCoins)
        #expect(options?.additionalPayments == [
            SendPayment(address: "bc1qfirst", amount: "0.1"), SendPayment(address: "bc1qsecond", amount: ""),
        ])
    }

    /// A recipient row left blank asks for nothing: the quote stands.
    @Test func aBlankRecipientRowLeavesTheQuote() {
        let flow = makeState().sendFlow
        let holding = bitcoin
        flow.selectedHolding = { holding }
        flow.furtherRecipients = [SendPaymentDraft(address: "", amount: " ")]
        #expect(flow.sendOptions(for: bitcoin)?.additionalPayments == [])
        #expect(!flow.optionsChangeTheQuote)
    }

    /// A Monero send carries its priority and recipients and nothing a
    /// Bitcoin send would; Normal is the quote's own, so it changes nothing.
    @Test func aMoneroSendCarriesItsPriority() {
        let flow = makeState().sendFlow
        let holding = monero
        flow.selectedHolding = { holding }
        flow.utxoFeeRate = "3"
        flow.utxoCoins = [CoinOutpoint(txid: "aa", vout: 1)]
        #expect(flow.sendOptions(for: monero) == SendOptions(
            feeRate: nil, feePriority: nil, coins: [], additionalPayments: []))
        #expect(!flow.optionsChangeTheQuote)
        flow.feePriority = .fast
        flow.furtherRecipients = [SendPaymentDraft(address: "4second", amount: "0.2")]
        #expect(flow.sendOptions(for: monero) == SendOptions(
            feeRate: nil, feePriority: .fast, coins: [],
            additionalPayments: [SendPayment(address: "4second", amount: "0.2")]))
        #expect(flow.optionsChangeTheQuote)
    }

    /// Chosen coins are the wallet's, so another wallet forgets them; the
    /// rate, priority and recipients are the network's, so another holding
    /// forgets them all, as closing the composer does.
    @Test func optionsAreForgottenWithWhatTheyBelongTo() {
        let flow = makeState().sendFlow
        flow.holdingKey = bitcoin.id
        flow.utxoFeeRate = "3"
        flow.utxoCoins = [CoinOutpoint(txid: "aa", vout: 1)]
        flow.furtherRecipients = [SendPaymentDraft(address: "bc1qfirst", amount: "0.1")]

        flow.walletId = "another wallet"
        #expect(flow.utxoCoins.isEmpty)
        #expect(flow.utxoFeeRate == "3" && flow.furtherRecipients.count == 1)

        flow.holdingKey = "ethereum:native"
        #expect(flow.utxoFeeRate.isEmpty && flow.furtherRecipients.isEmpty)

        flow.holdingKey = monero.id
        flow.feePriority = .slow
        flow.holdingKey = bitcoin.id
        #expect(flow.feePriority == .normal)

        flow.utxoFeeRate = "3"
        flow.feePriority = .fast
        flow.furtherRecipients = [SendPaymentDraft(address: "bc1qfirst", amount: "0.1")]
        flow.close()
        #expect(flow.utxoFeeRate.isEmpty && flow.utxoCoins.isEmpty && flow.furtherRecipients.isEmpty)
        #expect(flow.feePriority == .normal)
    }

    /// A send may be told to spend a coin only once it confirmed, while
    /// nothing holds it back and it is not frozen: core refuses any other.
    @Test func onlyConfirmedPlainUnfrozenCoinsAreOfferedToChoose() {
        func coin(confirmations: UInt64 = 3, hold: CoinHold? = nil, frozen: Bool = false) -> UnspentOutput {
            UnspentOutput(txid: "aa", vout: 0, address: "bc1qowner", amount: "0.5",
                          confirmations: confirmations, hold: hold, frozen: frozen)
        }
        #expect(coin().isChoosable)
        #expect(!coin(confirmations: 0).isChoosable)
        #expect(!coin(frozen: true).isChoosable)
        for hold in [CoinHold.maturing, .inscribed(inscriptions: ["aai0"]), .assets, .unlisted] {
            #expect(!coin(hold: hold).isChoosable)
        }
        let titles = Set([CoinHold.maturing, .inscribed(inscriptions: []), .assets, .unlisted].map(\.title))
        #expect(titles.count == 4, "Each hold says why in its own words")
    }
}
