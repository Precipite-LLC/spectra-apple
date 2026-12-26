import Foundation
import SpectraCore
import SwiftUI
import Testing

@testable import Spectra

/// The Dapps page, the browser and each approval sheet draw from what core
/// gives them, every optional row included, without signing or answering.
@MainActor
@Suite(.isolatedAppState, .serialized)
struct DappRenderTests: IsolatedAppStateSuite {
    enum Page: String, CaseIterable {
        case dapps, browser, connect, connectGovernance, signTransaction, signGovernance, signData, signPsbt, signListing
        case connectGenesis, signBabylon, signGenesis, signMessage

        /// Listings, Babylon stakes, PSBTs and messages are a Bitcoin page's;
        /// the rest a Cardano one's.
        var chain: Chain {
            switch self {
            case .dapps, .browser, .connect, .connectGovernance, .signTransaction, .signGovernance, .signData: .cardano
            case .signPsbt, .signListing, .connectGenesis, .signBabylon, .signGenesis, .signMessage: .bitcoin
            }
        }

        /// A Mac draws the browser's bar in the window's toolbar and its page
        /// in WebKit's own process, neither of which a window's content view
        /// caches, so there the browser renders blank.
        static var rendered: [Page] {
            #if os(macOS)
                allCases.filter { $0 != .browser }
            #else
                allCases
            #endif
        }
    }

    @Test(arguments: Page.rendered)
    func pageRenders(page: Page) async throws {
        let store = makeState()
        let wallet = WalletState(
            name: "Dapps", chainId: page.chain, address: page.chain == .bitcoin ? Self.bitcoinAddress : Self.address,
            signing: .seedPhrase(passwordProtected: true))
        let genesis = WalletState(
            name: "Rewards", chainId: .babylon, address: Self.genesisAddress,
            signing: .seedPhrase(passwordProtected: true))
        let state = DappBrowserState(walletId: wallet.id, bridge: bridge)
        let replies = Replies()
        let approval = { (request: DappApprovalRequest) in
            DappPendingApproval(
                id: 1, origin: "https://app.example", request: #"{"id":1,"method":"signTx","params":[]}"#,
                approval: DappApproval(
                    request: request, digest: "digest", signs: request != .connect && request != .connectGovernance),
                reply: { _, _ in replies.count += 1 })
        }
        let sheet = { (request: DappApprovalRequest) in
            AnyView(NavigationStack {
                DappApprovalView(store: store, wallet: wallet, state: state, pending: approval(request))
            })
        }
        let view: AnyView = switch page {
        case .dapps:
            AnyView(NavigationStack { WalletDappsView(store: store, wallet: wallet) })
        case .browser:
            AnyView(DappBrowserView(
                store: store, wallet: wallet,
                session: DappBrowserSession(
                    url: URL(string: "about:blank")!, walletId: wallet.id, chain: wallet.chainId, bridge: bridge)))
        case .connect: sheet(.connect)
        case .connectGovernance: sheet(.connectGovernance)
        case .signTransaction: sheet(.signTransaction(review: Self.transaction(governance: [])))
        case .signGovernance: sheet(.signTransaction(review: Self.transaction(governance: Self.governance)))
        case .signData:
            sheet(.signData(review: DappDataReview(address: Self.drep, key: .drep, text: nil, hex: "48656c6c6f")))
        case .signPsbt: sheet(.signPsbt(review: Self.psbt))
        case .signListing: sheet(.signListing(review: Self.listing))
        case .connectGenesis:
            sheet(.connectGenesis(wallets: [
                DappGenesisWallet(
                    walletId: genesis.id, name: genesis.name, address: Self.genesisAddress, digest: "rewards"),
                DappGenesisWallet(walletId: "other", name: "Savings", address: Self.genesisAddress, digest: "savings"),
            ]))
        case .signBabylon: sheet(.signBabylon(review: Self.stake))
        case .signGenesis:
            sheet(.signGenesis(review: DappGenesisReview(
                walletId: genesis.id, walletName: genesis.name, address: Self.genesisAddress, fee: "0.004", memo: nil,
                messages: [
                    .registerStake(
                        transactionId: Self.transactionId, amount: "0.05", finalityProviders: [Self.finalityProvider],
                        stakingBlocks: 64000, unbondingBlocks: 301),
                    .claimStakeRewards, .delegate(validator: Self.validator, amount: "10"),
                    .undelegate(validator: Self.validator, amount: "2.5"),
                    .claimDelegationRewards(validator: Self.validator),
                ])))
        case .signMessage:
            sheet(.signMessage(review: DappMessageReview(
                address: Self.bitcoinAddress, message: "Sign in to app.example\nNonce: 42", scheme: .bip322,
                genesisAddress: Self.genesisAddress)))
        }
        let window = try RenderWindow()
        defer { window.close() }
        window.show(view.frame(width: RenderWindow.phoneSize.width, height: RenderWindow.phoneSize.height)
            .background(.background))
        try await Task.sleep(for: .milliseconds(300))
        window.layout()
        try window.record(named: "Dapps: \(page.rawValue)")
        #expect(replies.count == 0, "Rendering must never answer the page")
    }

    @MainActor
    private final class Replies {
        var count = 0
    }

    private static let address =
        "addr1qx2fxv2umyhttkxyxp8x0dlpdt3k6cwng5pxj3jhsydzer3n0d3vllmyqwsx5wktcd8cc3sq835lu7drv2xwl2wywfgse35a3x"

    private static let bitcoinAddress = "bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3t4"

    /// Every kind of output a PSBT pays: an address, a runestone, other
    /// data and a script no address names.
    private static let psbt = DappPsbtReview(
        transactionId: "8d0f4e3c1a2b3c4d5e6f708192a3b4c5d6e7f8091a2b3c4d5e6f708192a3b4c5",
        coinChange: "-0.00123456", fee: "0.00002100",
        outputs: [
            DappPaymentReview(
                address: "bc1p5d7rjq7g6rdk2yhzks9smlaqtedr4dekq08ge8ztwac72sfr9rusxg3297", amount: "0.001",
                data: nil, runestone: false),
            DappPaymentReview(address: nil, amount: "0", data: "00c0a2331e010a", runestone: true),
            DappPaymentReview(address: nil, amount: "0", data: "68656c6c6f", runestone: false),
            DappPaymentReview(address: nil, amount: "0.00000546", data: nil, runestone: false),
        ],
        signedInputs: 2, unsignedInputs: 1, anyoneCanPay: true, finalizes: true, broadcasts: true)

    private static let token = DappAssetAmount(
        policyId: "f0ff48bbb7bbe9d59a40f1ce90e9e9d0ff5002ec48f232b49ca0fb9a", assetName: "48554e54", name: "HUNT",
        amount: "-250")

    private static let genesisAddress = "bbn1w508d6qejxtdg4y5r3zarvary0c5xw7kjx0yfa"
    private static let validator = "bbnvaloper1w508d6qejxtdg4y5r3zarvary0c5xw7kw5qm3v"
    private static let transactionId = "8d0f4e3c1a2b3c4d5e6f708192a3b4c5d6e7f8091a2b3c4d5e6f708192a3b4c5"
    private static let finalityProvider = "d23c2c25e1fcf8fd1c21b9a402c19e2e309e531e45e92fb1e9805b6056b0cc76"
    private static let drep = "drep1ygqq9r4lw3x5s7q8t0v2n6m4k3j9h8g7f5d2s0a9w8e7r6s5t4d3c2"
    private static let action = "gov_action1zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zygsq6dmejn"
    private static let anchor = DappAnchor(url: "https://app.example/reason.jsonld", hash: finalityProvider)

    /// A coin carrying an inscription, one the indexer does not name, and a
    /// rune.
    private static let listing = DappListingReview(
        coins: [DappListedCoin(
            outpoint: "\(transactionId):0", value: "0.00000546",
            inscriptions: [DappListedInscription(id: "\(transactionId)i0", number: 98_765_432, contentType: "image/webp")],
            unnamedInscriptions: 1,
            runes: [DappListedRune(id: "840000:3", name: "UNCOMMON•GOODS", symbol: "⧉", amount: "12")],
            paysAddress: bitcoinAddress, pays: "0.01500546", price: "0.015")],
        price: "0.015", unsignedInputs: 2, finalizes: false)

    /// Every optional row of a stake's: what a slashing burns, and what a
    /// withdrawal pays and where.
    private static let stake = DappBabylonReview(
        action: .allowSlashing, transactionId: transactionId, amount: "0.05", fee: "0.00002", burned: "0.00005",
        paysAddress: bitcoinAddress, receives: "0.04993", finalityProviders: [finalityProvider], stakingBlocks: 64000,
        unbondingBlocks: 301)

    private static let governance: [DappGovernanceItem] = [
        .vote(vote: DappVoteReview(drep: drep, own: true, action: action, choice: .yes, anchor: anchor)),
        .proposal(proposal: DappProposalReview(
            action: .treasuryWithdrawals(
                withdrawals: [DappTreasuryWithdrawal(address: address, amount: "250000")], guardrails: finalityProvider),
            deposit: "100000", returnAddress: address, returnsHere: false, anchor: anchor)),
        .drep(change: DappDrepChange(drep: drep, own: false, action: .register(deposit: "500", anchor: anchor))),
        .donation(amount: "5"), .treasuryValue(amount: "1500000000"),
    ]

    private static func transaction(governance: [DappGovernanceItem]) -> DappTransactionReview {
        DappTransactionReview(
            transactionId: transactionId,
            adaChange: "-12.345678", assetChanges: [token], fee: "0.181253",
            outputs: [
                DappOutputReview(address: address, ada: "10", assets: [token], isScript: true),
            ],
            scriptSpends: [DappOutputReview(address: address, ada: "4", assets: [token], isScript: true)],
            collateral: "5", mint: [DappAssetAmount(policyId: token.policyId, assetName: "4c50", name: nil, amount: "1")],
            stakeActions: [
                .register(deposit: "2"), .register(deposit: nil), .deregister(refund: "2"), .deregister(refund: nil),
                .delegateStake(pool: "pool1pu5jlj4q9w9jlxeu370a3c9myx47md5j5m2str0naunn2q3lkdy"),
                .delegateVote(drep: "Always abstain"), .withdraw(amount: "1.5"),
            ],
            governance: governance, message: "Swap on app.example", runsScripts: true, othersSign: true,
            signsWith: [address, "stake1uyehkck0lajq8gr28t9uxnuvgcqrc6070x3k9r8048z8y5gh6ffgw"])
    }
}
