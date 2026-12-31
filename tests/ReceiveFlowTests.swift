import Foundation
import SpectraCore
import Testing
@testable import Spectra

@MainActor
@Suite(.isolatedAppState)
struct ReceiveFlowTests: IsolatedAppStateSuite {
    /// A page that names its wallet — the wallet's own — opens on that
    /// wallet's address, not on a list asking which wallet; with nothing
    /// named, the list opens unless one wallet is all there is.
    @Test func aNamedOrOnlyWalletOpensOnItsAddress() {
        let state = makeState()
        let first = WalletState(name: "First", chainId: .ethereum)
        let second = WalletState(name: "Second", chainId: .bitcoin)
        state.walletDerivedCache = cache(receiving: [first, second])

        state.beginReceive(walletId: second.id)
        #expect(state.receiveFlow.isPresented)
        #expect(state.receiveFlow.opensOnAddress && state.receiveFlow.walletId == second.id)
        state.receiveFlow.reset()

        state.beginReceive()
        #expect(!state.receiveFlow.opensOnAddress && state.receiveFlow.walletId.isEmpty)
        state.receiveFlow.reset()

        state.beginReceive(walletId: "not a receiving wallet")
        #expect(!state.receiveFlow.opensOnAddress && state.receiveFlow.walletId.isEmpty)
        state.receiveFlow.reset()

        state.walletDerivedCache = cache(receiving: [first])
        state.beginReceive()
        #expect(state.receiveFlow.opensOnAddress && state.receiveFlow.walletId == first.id)
        state.receiveFlow.reset()
        #expect(!state.receiveFlow.opensOnAddress)
    }

    /// Receive is pushed over the page that opened it and no other, so Back
    /// returns there; closing it from that page closes it for the app.
    @Test func receiveIsPushedOverThePageThatOpenedIt() {
        let state = makeState()
        let wallet = WalletState(name: "First", chainId: .ethereum)
        state.walletDerivedCache = cache(receiving: [wallet])

        state.beginReceive(walletId: wallet.id, over: wallet.id)
        let overWallet = state.receiveFlowBinding(over: wallet.id)
        #expect(overWallet.wrappedValue)
        #expect(!state.receiveFlowBinding().wrappedValue)
        #expect(!state.receiveFlowBinding(over: "another page").wrappedValue)
        overWallet.wrappedValue = false
        #expect(!state.receiveFlow.isPresented)
        state.receiveFlow.reset()

        state.beginReceive()
        #expect(state.receiveFlowBinding().wrappedValue)
        #expect(!overWallet.wrappedValue)
        state.receiveFlow.reset()
    }

    private func cache(receiving wallets: [WalletState]) -> WalletDerivedCache {
        var cache = WalletDerivedCache.empty
        cache.walletById = Dictionary(uniqueKeysWithValues: wallets.map { ($0.id, $0) })
        cache.receiveEnabledWallets = wallets
        return cache
    }
}
