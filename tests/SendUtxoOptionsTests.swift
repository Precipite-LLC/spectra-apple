import SpectraCore
import Testing
@testable import Spectra

/// A Bitcoin send's fee rate, chosen coins and further recipients as the
/// composer hands them to core, and the coins it offers to choose. Core
/// judges each value when it builds; these guard what the app sends it.
@MainActor
@Suite(.isolatedAppState)
struct SendUtxoOptionsTests: IsolatedAppStateSuite {
    private let bitcoin = AssetHolding.fixture(name: "Bitcoin", symbol: "BTC", chainId: .bitcoin, amount: "1")

    /// Only a send of a network's own coin, where core says the network
    /// takes the options, sends them; every other send sends none.
    @Test func optionsGoOnlyWithACoinCoreSaysTakesThem() {
        #expect(takesUtxoSendOptions(chain: .bitcoin))
        #expect(!takesUtxoSendOptions(chain: .ethereum))
        #expect(!takesUtxoSendOptions(chain: .litecoin))

        let flow = makeState().sendFlow
        #expect(flow.utxoSendOptions(for: bitcoin) == UtxoSendOptions(feeRate: nil, coins: [], additionalPayments: []))
        #expect(flow.utxoSendOptions(for: nil) == nil)
        #expect(flow.utxoSendOptions(for: .fixture(
            name: "Ethereum", symbol: "ETH", chainId: .ethereum, amount: "1")) == nil)
        let token = AssetHolding.fixture(
            name: "Token", symbol: "TKN", chainId: .bitcoin, tokenStandard: .erc20, contractAddress: "token", amount: "1")
        #expect(!token.isNativeCoin)
        #expect(flow.utxoSendOptions(for: token) == nil)
    }

    /// An empty rate is the network's; what is typed goes to core as typed,
    /// trimmed, and every recipient row goes, blank or not, for core to judge.
    @Test func optionsCarryWhatWasTypedInOrder() {
        let flow = makeState().sendFlow
        flow.utxoFeeRate = " 12.5 "
        flow.utxoCoins = [CoinOutpoint(txid: "aa", vout: 1), CoinOutpoint(txid: "bb", vout: 0)]
        flow.furtherRecipients = [
            SendPaymentDraft(address: " bc1qfirst ", amount: "0.1"), SendPaymentDraft(address: "", amount: ""),
        ]
        let options = flow.utxoSendOptions(for: bitcoin)
        #expect(options?.feeRate == "12.5")
        #expect(options?.coins == flow.utxoCoins)
        #expect(options?.additionalPayments == [
            SendPayment(address: "bc1qfirst", amount: "0.1"), SendPayment(address: "", amount: ""),
        ])
    }

    /// Chosen coins are the wallet's, so another wallet forgets them; the
    /// rate and recipients are the network's, so another holding forgets
    /// all three, as closing the composer does.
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

        flow.holdingKey = bitcoin.id
        flow.utxoFeeRate = "3"
        flow.furtherRecipients = [SendPaymentDraft(address: "bc1qfirst", amount: "0.1")]
        flow.close()
        #expect(flow.utxoFeeRate.isEmpty && flow.utxoCoins.isEmpty && flow.furtherRecipients.isEmpty)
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
