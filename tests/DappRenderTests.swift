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
        case dapps, browser, connect, signTransaction, signData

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
            name: "Cardano", chainId: .cardano, address: Self.address, signing: .seedPhrase(passwordProtected: true))
        let state = DappBrowserState(walletId: wallet.id, bridge: bridge)
        let replies = Replies()
        let approval = { (request: DappApprovalRequest) in
            DappPendingApproval(
                id: 1, origin: "https://app.example", request: #"{"id":1,"method":"signTx","params":[]}"#,
                approval: DappApproval(request: request, digest: "digest", signs: request != .connect),
                reply: { _, _ in replies.count += 1 })
        }
        let view: AnyView = switch page {
        case .dapps:
            AnyView(NavigationStack { WalletDappsView(store: store, wallet: wallet) })
        case .browser:
            AnyView(DappBrowserView(
                store: store, wallet: wallet,
                session: DappBrowserSession(url: URL(string: "about:blank")!, walletId: wallet.id, bridge: bridge)))
        case .connect:
            AnyView(NavigationStack {
                DappApprovalView(store: store, wallet: wallet, state: state, pending: approval(.connect))
            })
        case .signTransaction:
            AnyView(NavigationStack {
                DappApprovalView(
                    store: store, wallet: wallet, state: state,
                    pending: approval(.signTransaction(review: Self.transaction)))
            })
        case .signData:
            AnyView(NavigationStack {
                DappApprovalView(
                    store: store, wallet: wallet, state: state,
                    pending: approval(.signData(review: DappDataReview(
                        address: Self.address, stakeKey: true, text: nil, hex: "48656c6c6f"))))
            })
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

    private static let token = DappAssetAmount(
        policyId: "f0ff48bbb7bbe9d59a40f1ce90e9e9d0ff5002ec48f232b49ca0fb9a", assetName: "48554e54", name: "HUNT",
        amount: "-250")

    private static let transaction = DappTransactionReview(
        transactionId: "8d0f4e3c1a2b3c4d5e6f708192a3b4c5d6e7f8091a2b3c4d5e6f708192a3b4c5",
        adaChange: "-12.345678", assetChanges: [token], fee: "0.181253",
        outputs: [
            DappOutputReview(address: address, ada: "10", assets: [token], isScript: true),
        ],
        collateral: "5", mint: [DappAssetAmount(policyId: token.policyId, assetName: "4c50", name: nil, amount: "1")],
        stakeActions: [
            .register(deposit: "2"), .register(deposit: nil), .deregister(refund: "2"), .deregister(refund: nil),
            .delegateStake(pool: "pool1pu5jlj4q9w9jlxeu370a3c9myx47md5j5m2str0naunn2q3lkdy"),
            .delegateVote(drep: "Always abstain"), .withdraw(amount: "1.5"),
        ],
        message: "Swap on app.example", runsScripts: true, othersSign: true,
        signsWith: [address, "stake1uyehkck0lajq8gr28t9uxnuvgcqrc6070x3k9r8048z8y5gh6ffgw"])
}
