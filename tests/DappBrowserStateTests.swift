import Foundation
import SpectraCore
import Testing
@testable import Spectra

/// The dapp browser forwards a page's calls to core and answers each one
/// exactly once: at once for a read, after the user for an approval, and with
/// a decline for whatever is still waiting when the browser closes.
@MainActor
@Suite(.isolatedAppState)
struct DappBrowserStateTests: IsolatedAppStateSuite {
    /// What the page's promises were settled with, in order.
    @MainActor
    private final class Replies {
        var answers: [(json: String?, error: String?)] = []
        func reply(_ json: String?, _ error: String?) { answers.append((json, error)) }
    }

    private let site = "https://app.example"

    @Test func anAddressNamesAnHttpsPageOrNone() {
        #expect(dappPageURL("app.example")?.absoluteString == "https://app.example")
        #expect(dappPageURL(" https://app.example:8443/swap ")?.absoluteString == "https://app.example:8443/swap")
        #expect(dappPageURL("http://app.example") == nil)
        #expect(dappPageURL("javascript:alert(1)") == nil)
        #expect(dappPageURL("https://pool.example@app.example") == nil)
        #expect(dappPageURL("") == nil)
        #expect(dappOrigin(scheme: "https", host: "app.example", port: 0) == "https://app.example")
        #expect(dappOrigin(scheme: "https", host: "app.example", port: 8443) == "https://app.example:8443")
    }

    /// A page gets the provider core gives the wallet's network, posting to
    /// the handler the browser registers, and a network that connects to no
    /// dapps gets none.
    @Test func theBrowserInjectsTheWalletNetworksProvider() throws {
        #expect(dappProviderScript(chain: .ethereum) == nil)
        for chain in [Chain.cardano, .bitcoin, .bitcoinTestnet4, .ethereum] {
            let session = DappBrowserSession(
                url: URL(string: "about:blank")!, walletId: "wallet", chain: chain, bridge: bridge)
            let injected = session.webView.configuration.userContentController.userScripts.map(\.source)
            session.close()
            guard let provider = dappProviderScript(chain: chain) else {
                #expect(injected.isEmpty, "\(chain.id)")
                continue
            }
            #expect(injected == [provider], "\(chain.id)")
            #expect(provider.contains("messageHandlers.\(DappBrowserSession.messageHandler)"), "\(chain.id)")
        }
    }

    @Test func connectingWaitsForTheUserAndClosingDeclinesTheRest() async throws {
        let wallet = try await importCardanoWallet()
        let state = DappBrowserState(walletId: wallet.id, bridge: bridge)
        let replies = Replies()

        await state.receive(request: call(1, "isEnabled"), origin: site, reply: replies.reply)
        #expect(try result(replies.answers.last) == false, "a read is answered at once")

        await state.receive(request: call(2, "enable"), origin: site, reply: replies.reply)
        await state.receive(request: call(3, "enable"), origin: site, reply: replies.reply)
        #expect(state.approvals.map(\.id) == [2, 3], "approvals wait in the order the page asked")
        #expect(replies.answers.count == 1)
        let connect = try #require(state.approvals.first)
        #expect(connect.approval.request == .connect && !connect.approval.signs)

        try await state.approve(connect, digest: connect.approval.digest, password: nil)
        #expect(try (answer(replies.answers.last)["result"] as? [Any])?.isEmpty == true, "it asked for no extension")
        #expect(try await bridge.ready().dappConnections(walletId: wallet.id).map(\.origin) == [site])
        let second = try #require(state.approvals.first)
        state.decline(second)
        #expect(try errorCode(replies.answers.last) == -3)
        state.decline(second)
        #expect(replies.answers.count == 3, "a request is answered once")

        await state.receive(request: call(4, "enable"), origin: "https://other.example", reply: replies.reply)
        #expect(state.approvals.count == 1)
        state.close()
        #expect(state.approvals.isEmpty)
        #expect(try errorCode(replies.answers.last) == -3, "closing the browser declines what waits")
        await state.receive(request: call(5, "enable"), origin: "https://late.example", reply: replies.reply)
        #expect(try errorCode(replies.answers.last) == -3, "an approval core gives after closing is declined")
        #expect(state.approvals.isEmpty)
    }

    @Test func anHttpPageReachesNothing() async throws {
        let wallet = try await importCardanoWallet()
        let state = DappBrowserState(walletId: wallet.id, bridge: bridge)
        let replies = Replies()
        await state.receive(request: call(1, "enable"), origin: "http://app.example", reply: replies.reply)
        #expect(try errorCode(replies.answers.last) == -3, "core refuses an http page in CIP-30's terms")
        #expect(state.approvals.isEmpty)
    }

    private func importCardanoWallet() async throws -> WalletState {
        let words = try #require(seedPhraseLengths(chain: .cardano).first).wordCount
        let outcome = try await bridge.ready().importWallets(commit: WalletImportCommit(
            password: nil,
            request: WalletImportRequest(walletName: "Cardano", chain: .cardano, kind: .phrase),
            derivationPath: nil,
            derivationOverrides: WalletDerivationOverrides(passphrase: nil, hmacKey: nil),
            seedPhrase: try generateSeedPhrase(chain: .cardano, wordCount: words),
            privateKey: nil, restoreHeight: nil, namedAccount: nil, tonWalletVersion: nil, upgradeWalletId: nil))
        return try #require(outcome.wallets.first)
    }

    private func call(_ id: Int, _ method: String) -> String {
        #"{"id":\#(id),"method":"\#(method)","params":[]}"#
    }

    private func answer(_ reply: (json: String?, error: String?)?) throws -> [String: Any] {
        let reply = try #require(reply)
        let json = try #require(reply.json)
        return try #require(try JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any])
    }

    private func result(_ reply: (json: String?, error: String?)?) throws -> Bool? {
        try answer(reply)["result"] as? Bool
    }

    private func errorCode(_ reply: (json: String?, error: String?)?) throws -> Int {
        try #require((try answer(reply)["error"] as? [String: Any])?["code"] as? Int)
    }
}
