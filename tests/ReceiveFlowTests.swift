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

    private func cache(receiving wallets: [WalletState]) -> WalletDerivedCache {
        var cache = WalletDerivedCache.empty
        cache.walletById = Dictionary(uniqueKeysWithValues: wallets.map { ($0.id, $0) })
        cache.receiveEnabledWallets = wallets
        return cache
    }
}
