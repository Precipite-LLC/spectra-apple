import Foundation
import SpectraCore
import SwiftUI
extension AppState {
    /// Open on `walletId`'s address, or on the only wallet's when one can
    /// receive; otherwise on the list of wallets, none selected. `page` is
    /// the page that pushes it, and that Back returns to.
    func beginReceive(walletId: String? = nil, over page: String? = nil) {
        let wallets = receiveEnabledWallets
        guard !wallets.isEmpty else { return }
        let chosen = wallets.first { $0.id == walletId } ?? (wallets.count == 1 ? wallets[0] : nil)
        receiveFlow.walletId = chosen?.id ?? ""
        receiveFlow.opensOnAddress = chosen != nil
        syncReceiveAssetSelection()
        receiveFlow.presentingPage = page
        receiveFlow.isPresented = true
    }
    /// Whether Receive is pushed over `page`.
    func receiveFlowBinding(over page: String? = nil) -> Binding<Bool> {
        Binding(
            get: { self.receiveFlow.isPresented && self.receiveFlow.presentingPage == page },
            set: { self.receiveFlow.isPresented = $0 })
    }
    func syncReceiveAssetSelection() {
        receiveFlow.holdingKey = selectedReceiveCoin(for: receiveFlow.walletId)?.id ?? ""
        receiveFlow.clearAddress()
    }
    func refreshReceiveAddress() async {
        let requestId = UUID()
        receiveFlow.requestId = requestId
        receiveFlow.resolvedAddress = ""
        receiveFlow.error = nil
        receiveFlow.isResolving = false
        guard let wallet = wallet(for: receiveFlow.walletId),
            let coin = selectedReceiveCoin(for: receiveFlow.walletId) else { return }
        let chain = coin.chainId
        receiveFlow.isResolving = true
        defer {
            if receiveFlow.requestId == requestId { receiveFlow.isResolving = false }
        }
        do {
            let address = try await self.bridge.ready().receiveAddress(
                walletId: wallet.id, chain: chain, reserve: true)
            guard !Task.isCancelled, receiveFlow.requestId == requestId,
                receiveFlow.walletId == wallet.id, receiveFlow.holdingKey == coin.id else { return }
            receiveFlow.resolvedAddress = address ?? ""
            if address == nil { receiveFlow.error = AppLocalization.string("No receive address is available for this wallet and network.") }
        } catch {
            guard !Task.isCancelled, receiveFlow.requestId == requestId else { return }
            receiveFlow.error = userErrorMessage(error)
        }
    }
    func availableReceiveCoins(for walletId: String) -> [AssetHolding] { walletDerivedCache.availableReceiveCoinsByWalletId[walletId] ?? [] }
    /// Choose the native holding, or the first token if none is native,
    /// for the receive screen's symbol and icon. This does not select an address.
    func selectedReceiveCoin(for walletId: String) -> AssetHolding? {
        let receiveCoins = availableReceiveCoins(for: walletId)
        return receiveCoins.first(where: \.isNativeCoin) ?? receiveCoins.first
    }
    var receiveEnabledWallets: [WalletState] { walletDerivedCache.receiveEnabledWallets }
    var canBeginReceive: Bool { !receiveEnabledWallets.isEmpty }
}
